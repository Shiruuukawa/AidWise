import 'package:flutter_test/flutter_test.dart';
import 'package:aid_wise/data/chat_service.dart';
import 'package:aid_wise/data/guide_repository.dart';
import 'package:aid_wise/data/local_assistant.dart';
import 'package:aid_wise/data/assistant_language.dart';
import 'package:aid_wise/data/project_links.dart';
import 'package:aid_wise/data/easter_egg_service.dart';

void main() {
  final repository = GuideRepository.instance;
  late LocalAssistant assistant;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await repository.load();
    await AssistantLanguage.load();
    await EasterEggService.load();
    assistant = LocalAssistant(repository);
  });
  LocalAnswer ask(
    String text, {
    bool fil = false,
    Set<String> kit = const {},
    List<ChatMessage> history = const [],
  }) => assistant.answer(
    [...history, ChatMessage(text, fromUser: true)],
    filipino: fil,
    kit: kit,
  );
  test('all source guides are present', () {
    expect(repository.allInjuries.length, 84);
  });
  test('English and Filipino nosebleed retrieval', () {
    expect(ask('My nose is bleeding').guideId, 'nose--nosebleed');
    final result = ask('Dumudugo ang ilong ko', fil: true);
    expect(result.guideId, 'nose--nosebleed');
    expect(result.text, isNot(contains('Kaugnay na guide')));
  });
  test('clarify ambiguous injury and resolve body part', () {
    final result = ask('I have a minor cut');
    expect(result.guideId, isNull);
    expect(result.text, startsWith('Which body part'));
    final next = ask(
      'hand',
      history: [
        const ChatMessage('I have a minor cut', fromUser: true),
        ChatMessage(result.text, fromUser: false),
      ],
    );
    expect(next.guideId, 'hands-and-fingers--hand-cuts');
  });
  test('unsupported ankle sprain is not silently replaced by wrist sprain', () {
    expect(ask('I sprained my ankle').guideId, isNull);
  });
  test(
    'urgent symptoms and medication questions do not return a diagnosis',
    () {
      final urgent = ask('I have a cut and the bleeding wont stop');
      expect(urgent.clinic, isTrue);
      expect(urgent.guideId, isNull);
      expect(urgent.text, contains('medical help now'));
      expect(ask('What dose of ibuprofen should I take?').guideId, isNull);
    },
  );
  test('facility and kit queries use app information', () {
    expect(ask('Where is the campus clinic?').text, contains('Room 105'));
    expect(
      ask('What supplies do I have?', kit: {'gauze'}).text,
      contains('Sterile gauze pads'),
    );
    expect(ask('What supplies do I have?').text, contains('No supplies'));
  });
  test('quoted reply retains its guide context', () {
    final old = ask('Nosebleed');
    final history = [
      const ChatMessage('Nosebleed', fromUser: true),
      ChatMessage(old.text, fromUser: false, guideId: old.guideId),
      const ChatMessage('How long?', fromUser: true, reference: null),
    ];
    final next = assistant.answer(
      [
        ...history.take(2),
        ChatMessage('How long?', fromUser: true, reference: old.text),
      ],
      filipino: false,
      kit: {},
    );
    expect(next.guideId, 'nose--nosebleed');
  });
  test('Filipino mode retrieves matching guide', () {
    final result = ask('Wrist bruise', fil: true);
    expect(result.guideId, 'wrists--wrist-bruise-contusion');
    expect(result.text, isNot(contains('Kaugnay na guide')));
  });
  test('off-topic prompts get a bounded reply', () {
    expect(ask('Who is the president?').text, contains('president'));
  });
  test('repeated greetings use different replies', () {
    final first = ask('Hi');
    final second = ask(
      'Hello',
      history: [
        const ChatMessage('Hi', fromUser: true),
        ChatMessage(first.text, fromUser: false),
      ],
    );
    expect(second.text, isNot(first.text));
  });
  test('unclear requests ask for more detail', () {
    final answer = ask('I need some help');
    expect(answer.text, contains('What happened'));
  });
  test('urgent responses bypass animation', () {
    expect(ask('I cannot breathe').immediate, isTrue);
    expect(ask('Where is the campus clinic?').immediate, isFalse);
  });
  test('slang normalization and greetings', () {
    expect(LocalAssistant.normalize('hiiii'), 'hi');
    expect(LocalAssistant.normalize('how r u?'), 'how are you');
    expect(LocalAssistant.normalize('nadulas aq kanina'), 'nadulas ako kanina');
    expect(LocalAssistant.normalize('sa ankl ko po'), 'sa ankle ko po');
    expect(ask('hiiii').text, contains('How are you'));
    expect(ask('how r u?').text, contains('thanks for asking'));
    expect(ask('uhm').text, contains('No rush'));
    expect(ask('tysm').text, contains('welcome'));
  });
  test('identity and capability questions use app facts', () {
    expect(ask('what should i call u?').text, contains('Mr. P. Wise'));
    expect(
      ask('what information do you know about AidWise?').text,
      contains('City College of Tagaytay'),
    );
    expect(ask('who is Taylor Swift?').text, contains('Taylor Swift'));
  });
  test(
    'assistant understands either language and uses selected output language',
    () {
      expect(ask('nadulas aq kanina huhu').text, contains('Which body part'));
      expect(ask('how r u?', fil: true).text, contains('salamat'));
      expect(ask('Dumudugo ang ilong ko').guideId, 'nose--nosebleed');
      expect(
        ask('Dumudugo ang ilong ko').text,
        isNot(contains('Related AidWise guide')),
      );
    },
  );
  test('injury follow-up uses user wording without diagnosing', () {
    final first = ask('nadulas aq kanina');
    final history = [
      const ChatMessage('nadulas aq kanina', fromUser: true),
      ChatMessage(first.text, fromUser: false),
    ];
    final next = ask('sa ankl ko po', history: history);
    expect(next.guideId, isNull);
    expect(next.text, contains('ankle'));
    final unsupported = ask('napilay ang ankle ko');
    expect(unsupported.guideId, isNull);
  });
  test('a brief acknowledgement does not erase the affected body part', () {
    final first = ask('nadulas aq kanina');
    final secondHistory = [
      const ChatMessage('nadulas aq kanina', fromUser: true),
      ChatMessage(first.text, fromUser: false),
    ];
    final second = ask('sa ankl ko po', history: secondHistory);
    final thirdHistory = [
      ...secondHistory,
      const ChatMessage('sa ankl ko po', fromUser: true),
      ChatMessage(second.text, fromUser: false),
    ];
    final third = ask('oo', history: thirdHistory);
    final fourth = ask(
      'namamaga',
      history: [
        ...thirdHistory,
        const ChatMessage('oo', fromUser: true),
        ChatMessage(third.text, fromUser: false),
      ],
    );
    expect(fourth.guideId, 'ankles--ankle-swelling');
  });
  test('common typo in emergency message still prioritizes help', () {
    expect(ask('my friend is unconcious').immediate, isTrue);
    expect(ask('di na humihinga').immediate, isTrue);
    expect(ask('my friend is unconcious').guideId, isNull);
  });
  test('chat serialization stays backward compatible', () {
    final old = ChatMessage.fromJson({'text': 'old reply', 'fromUser': false});
    expect(old.guideId, isNull);
    final current = ChatMessage.fromJson(
      const ChatMessage(
        'new reply',
        fromUser: false,
        guideId: 'nose--nosebleed',
        clinic: true,
      ).toJson(),
    );
    expect(current.guideId, 'nose--nosebleed');
    expect(current.clinic, isTrue);
  });
  test('catalog is loaded from JSON', () {
    expect(AssistantLanguage.intents.length, greaterThanOrEqualTo(40));
    expect(AssistantLanguage.aliases.length, greaterThan(500));
    expect(
      AssistantLanguage.intents.expand((i) => i.patterns).length,
      greaterThan(900),
    );
  });
  test('greetings with typos and filler match whole message', () {
    expect(ask('helow po').text, startsWith('Hi!'));
    expect(
      ask('hello, how are you today?').text,
      contains('thanks for asking'),
    );
    expect(ask('thnks').text, contains('welcome'));
    expect(ask('helo how r u?').text, contains('thanks for asking'));
  });
  test('unknown subjects are acknowledged without invented facts', () {
    final first = ask('What is black pink?');
    expect(first.text, contains('black pink'));
    expect(first.guideId, isNull);
    expect(first.clinic, isFalse);
    final second = ask(
      'What is black pink?',
      history: [
        const ChatMessage('What is black pink?', fromUser: true),
        ChatMessage(first.text, fromUser: false),
      ],
    );
    expect(second.text, contains('black pink'));
    expect(second.text, isNot(first.text));
    expect(ask('Who is Taylor Swift?').guideId, isNull);
  });
  test('unknown templates rotate without repeating immediately', () {
    final history = <ChatMessage>[];
    final outputs = <String>{};
    for (var i = 0; i < 8; i++) {
      final result = ask('zqx unfamiliar nonsense', history: history);
      outputs.add(result.text);
      history.add(const ChatMessage('zqx unfamiliar nonsense', fromUser: true));
      history.add(ChatMessage(result.text, fromUser: false));
    }
    expect(outputs.length, 8);
  });
  test('app information and links are verified local facts', () {
    final developer = ask('who made the app');
    expect(developer.text, contains('student-developed'));
    expect(developer.links, contains('github'));
    expect(ask('where can i view the app?').links, contains('website'));
    expect(ask('website and github').links, containsAll(['website', 'github']));
    expect(ask('show me the source code').links, contains('github'));
    expect(aidWiseLinks['website'], aidWiseWebsite);
    expect(aidWiseLinks['github'], aidWiseGitHub);
  });
  test('link metadata persists without breaking old history', () {
    final message = ChatMessage.fromJson(
      const ChatMessage(
        'Links',
        fromUser: false,
        links: ['website', 'github'],
      ).toJson(),
    );
    expect(message.links, ['website', 'github']);
    expect(
      ChatMessage.fromJson({'text': 'old', 'fromUser': false}).links,
      isEmpty,
    );
  });
  test('injury content takes precedence over greeting', () {
    expect(ask('hi my friend is unconcious').immediate, isTrue);
    expect(ask('hello my nose is bleeding').guideId, 'nose--nosebleed');
    expect(ask('hi i slipped earlier').text, contains('body part'));
  });
  test('wrist cuts do not substitute a different body area', () {
    final result = ask('I cut my wrist');
    expect(result.immediate, isTrue);
    expect(result.clinic, isTrue);
    expect(result.guideId, isNull);
    expect(result.text, contains('wrist-cut guide'));
  });
  test('suggested questions and guide catalog coverage', () {
    final result = ask('What is a sprain?');
    expect(result.text, contains('ligament'));
    expect(result.text, contains('Shoulder Sprain'));
    expect(result.text, contains('Arm Sprain'));
    expect(result.text, contains('Wrist Sprain'));
    expect(result.text, isNot(contains('Ankle Sprain')));
    expect(AssistantLanguage.guideIndex.length, 84);
    expect(
      AssistantLanguage.guideIndex.values.every((v) => v.isNotEmpty),
      isTrue,
    );
  });
  test('earlier injury context survives intervening small talk', () {
    final history = <ChatMessage>[];
    for (final question in ['swelling', 'thanks', 'hello']) {
      final a = ask(question, history: history);
      history.add(ChatMessage(question, fromUser: true));
      history.add(ChatMessage(a.text, fromUser: false, guideId: a.guideId));
    }
    final a = ask('hand', history: history);
    expect(a.guideId, isNull);
    expect(a.text, contains('swelling'));
    expect(a.text, contains('hand'));
  });
  test('15 distinct response variants in each intent in both languages', () {
    for (final intent in AssistantLanguage.intents) {
      expect(intent.responses.toSet().length, greaterThanOrEqualTo(15));
      expect(
        AssistantLanguage.responses(intent, true).toSet().length,
        greaterThanOrEqualTo(15),
      );
    }
  });
  test('Easter egg responds only to a named-person question', () {
    final a = ask('Who is Isha?');
    expect(a.extraMessage, contains('Inar aro taka, siren 💜'));
    expect(ask('Sino si Crisha May?', fil: true).extraMessage, isNotNull);
    expect(ask('May sugat ako').extraMessage, isNull);
    expect(ask('Who is May? I cannot breathe').immediate, isTrue);
  });
  test('Filipino injury followups use Filipino headings', () {
    final history = <ChatMessage>[];
    for (final question in ['nadulas ako kanina', 'sa ankle po', 'gasgas po']) {
      final result = ask(question, history: history, fil: true);
      history.add(ChatMessage(question, fromUser: true));
      history.add(
        ChatMessage(result.text, fromUser: false, guideId: result.guideId),
      );
    }
    final answer = ask('ankle scratch', history: history, fil: true);
    expect(answer.guideId, 'ankles--ankle-scratch');
    expect(answer.text, isNot(contains('Kaugnay na guide')));
  });

  test('v1.1.3 social replies resolve the previous greeting question', () {
    final greeting = ask('hi');
    final history = [
      const ChatMessage('hi', fromUser: true),
      ChatMessage(greeting.text, fromUser: false),
    ];
    for (final text in [
      'doing good',
      'doing pretty well today',
      'feeling great',
      'ayos naman ako',
      'goods lang',
    ]) {
      final result = ask(text, history: history);
      expect(result.text, isNot(contains('not sure I understood')));
      expect(
        AssistantLanguage.byId('positive')!.responses,
        contains(result.text),
      );
    }
    expect(
      AssistantLanguage.responses(AssistantLanguage.byId('positive')!, true),
      contains(ask('doing good', history: history, fil: true).text),
    );
  });
  test('v1.1.3 version paraphrases resolve to current app version', () {
    for (final prompt in [
      'What version is this app?',
      'What version is the app',
      'Could you tell me which version this app uses?',
      'What is the version of this application?',
      'Anong version nitong app?',
    ]) {
      final result = ask(prompt);
      expect(result.text, contains('1.1.6'));
      expect(result.text, isNot(contains('Settings displays')));
      expect(result.links, contains('releases'));
    }
    expect(
      ask('what version of Windows is this?').links,
      isNot(contains('releases')),
    );
  });
  test('v1.1.3 burn guidance and followup use full history', () {
    final first = ask('i burnt my arm');
    expect(
      first.guideId,
      'shoulders-and-arms--arm-burns-thermal-chemical-or-sun',
    );
    expect(first.text, contains('20 minutes'));
    expect(first.text, contains('First-aid steps'));
    expect(first.text, isNot(contains('Related AidWise guide')));
    final history = [
      const ChatMessage('i burnt my arm', fromUser: true),
      ChatMessage(first.text, fromUser: false, guideId: first.guideId),
      const ChatMessage('thanks', fromUser: true),
      const ChatMessage('You’re welcome.', fromUser: false),
    ];
    final next = ask('what do i do?', history: history);
    expect(next.guideId, first.guideId);
    expect(next.text, contains('20 minutes'));
    expect(
      ask('ano dapat kong gawin?', history: history, fil: true).text,
      contains('20 minuto'),
    );
    expect(ask('chemical', history: history).immediate, isTrue);
    expect(ask('what do i do?').guideId, isNull);
  });
  test('v1.1.3 Easter egg supports natural identity questions', () {
    final initial = [
      const ChatMessage(
        'Help me find a first-aid guide for Eyes.',
        fromUser: true,
      ),
      const ChatMessage('What happened to your eye?', fromUser: false),
    ];
    for (final prompt in [
      'Do you know who is Isha May?',
      'Can you tell me who is Crisha?',
      'Do you know who Yazu is?',
      'Alam mo ba kung sino si Yazuka?',
      'Kilala mo ba si Crisha May?',
      'Who is May?',
    ]) {
      expect(
        ask(prompt, history: initial).extraMessage,
        contains('Inar aro taka, siren 💜'),
      );
    }
    expect(ask('May sugat ako').extraMessage, isNull);
    expect(ask('Who is Isha? I cannot breathe').immediate, isTrue);
  });
  test(
    'v1.1.3 medical replies include direct instructions without guide heading',
    () {
      final a = ask('I have a cut on my hand');
      expect(a.guideId, 'hands-and-fingers--hand-cuts');
      expect(a.text, contains('First-aid steps'));
      expect(a.text, isNot(contains('Related AidWise guide:')));
    },
  );

  test('v1.1.4 gratitude takes priority over acknowledgement', () {
    final history = [
      const ChatMessage('I have a bruise on my arm', fromUser: true),
      const ChatMessage(
        'First-aid steps',
        fromUser: false,
        guideId: 'shoulders-and-arms--arm-bruises-contusion',
      ),
    ];
    final thankIntent = AssistantLanguage.byId('thanks')!;
    for (final prompt in [
      'okay, thank you',
      'okay, thank youu',
      'ty',
      'thank u',
      'thanks',
      'thank you Mr P Wise',
      'okay salamat po',
      'thanks for helping me',
    ]) {
      expect(
        AssistantLanguage.responses(thankIntent, false),
        contains(ask(prompt, history: history).text),
        reason: prompt,
      );
      expect(
        AssistantLanguage.responses(thankIntent, true),
        contains(ask(prompt, history: history, fil: true).text),
        reason: prompt,
      );
    }
    expect(
      ask('thanks but my bleeding wont stop', history: history).immediate,
      isTrue,
    );
    expect(thankIntent.responses.toSet().length, 20);
  });

  test('v1.1.4 wrist cut followup gives distinct practical steps', () {
    final first = ask('i cut my wrist');
    final history = [
      const ChatMessage('i cut my wrist', fromUser: true),
      ChatMessage(first.text, fromUser: false),
    ];
    final follow = ask('what should i do', history: history);
    expect(follow.text, isNot(first.text));
    expect(follow.text, contains('First-aid steps for a wrist cut'));
    expect(follow.text, contains('clean running water'));
    expect(follow.text, contains('emergency services'));
    expect(follow.clinic, isTrue);
    expect(follow.guideId, isNull);
    expect(ask('on purpose', history: history).immediate, isTrue);
  });

  test('v1.1.4 medical reply keeps guide metadata without inline sources', () {
    final result = ask('I have bruises on my arm');
    expect(result.guideId, 'shoulders-and-arms--arm-bruises-contusion');
    expect(result.text, contains('First-aid steps'));
    expect(result.text, isNot(contains('Sources:')));
    expect(result.text, isNot(contains('I’m sorry you’re dealing with this.')));
  });

  test('v1.1.4 quoted user message restores earlier injury topic', () {
    const original = ChatMessage('I have bruises on my arm', fromUser: true);
    final history = [
      original,
      const ChatMessage(
        'Arm bruise care',
        fromUser: false,
        guideId: 'shoulders-and-arms--arm-bruises-contusion',
      ),
      const ChatMessage('My nose is bleeding', fromUser: true),
      const ChatMessage(
        'Nosebleed care',
        fromUser: false,
        guideId: 'nose--nosebleed',
      ),
      ChatMessage(
        'what should i do?',
        fromUser: true,
        reference: original.text,
        referenceIndex: 0,
        referenceFromUser: true,
      ),
    ];
    final result = assistant.answer(history, filipino: false, kit: {});
    expect(result.guideId, 'shoulders-and-arms--arm-bruises-contusion');
    final restored = ChatMessage.fromJson(history.last.toJson());
    expect(restored.referenceIndex, 0);
    expect(restored.referenceFromUser, isTrue);
  });

  test('v1.1.4 simplify shortcut targets exact guide', () {
    final guide = repository.injury(
      'shoulders-and-arms--arm-bruises-contusion',
    )!;
    final result = assistant.answer(
      [
        ChatMessage(
          'Give me a simpler explanation of the first-aid steps for ${guide.name}.',
          fromUser: true,
        ),
      ],
      filipino: false,
      kit: {},
      initialGuideId: guide.id,
    );
    expect(result.guideId, guide.id);
    expect(result.text, contains('simpler words'));
    expect(result.text, contains('15 to 20 minutes'));
    expect(result.text, isNot(contains('Sources:')));
  });

  test('v1.1.5 varied medical concern precedes steps', () {
    final result = ask('I have bruises on my arm');
    final openings = AssistantLanguage.clinical['concern_self']!;
    expect(openings.any((v) => result.text.startsWith(v)), isTrue);
    final result2 = ask(
      'I have a minor cut on my hand',
      history: [
        const ChatMessage('I have bruises on my arm', fromUser: true),
        ChatMessage(result.text, fromUser: false, guideId: result.guideId),
      ],
    );
    expect(openings.any((v) => result2.text.startsWith(v)), isTrue);
    expect(
      result2.text.split('\\n\\n').first,
      isNot(result.text.split('\\n\\n').first),
    );
  });

  test('v1.1.5 specific patient and body area survive follow-up', () {
    final first = ask('My classmate hurt her arm');
    expect(first.text, contains('her arm'));
    expect(first.text, isNot(contains('shoulder or arm')));
    final next = ask(
      'bruise',
      history: [
        const ChatMessage('My classmate hurt her arm', fromUser: true),
        ChatMessage(first.text, fromUser: false),
      ],
    );
    expect(next.guideId, 'shoulders-and-arms--arm-bruises-contusion');
    expect(
      AssistantLanguage.clinical['concern_female']!.any(
        (opening) => next.text.startsWith(opening),
      ),
      isTrue,
    );
    expect(ask('My friend hurt his arm').text, contains('his arm'));
    expect(ask('My classmate hurt an arm').text, contains('his arm'));
    expect(ask('My arm hurts').text, contains('your arm'));
  });

  test('v1.1.5 informal greetings and polite closings', () {
    final greetings = AssistantLanguage.byId('greeting')!.responses;
    for (final phrase in [
      'helloe',
      'hellow',
      'hellow buddy',
      'henlo',
      'h3ll0',
      'hewwo',
      'hellow po',
    ]) {
      expect(greetings, contains(ask(phrase).text), reason: phrase);
    }
    for (final phrase in [
      "that's all, thank you",
      'that is all, thanks',
      'tenkyu po',
      'yun lang salamat po',
      'thnks mr p wise',
    ]) {
      expect(
        AssistantLanguage.byId('thanks')!.responses,
        contains(ask(phrase).text),
        reason: phrase,
      );
      expect(
        AssistantLanguage.responses(AssistantLanguage.byId('thanks')!, true),
        contains(ask(phrase, fil: true).text),
        reason: phrase,
      );
    }
  });

  test('v1.1.5 translated guide title and new content', () {
    final guide = repository.injury('eyes--eye-redness')!;
    expect(repository.hasFilipino(guide.id), isTrue);
    expect(repository.displayName(guide, true), 'Pamumula ng mata');
    expect(
      repository.displayGuide(guide, true).steps.length,
      guide.steps.length,
    );
  });
}
