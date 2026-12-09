import 'dart:convert';

import 'package:flutter/services.dart';

import 'chat_service.dart';
import 'app_version.dart';

class AssistantIntent {
  final String id;
  final List<String> patterns;
  final List<String> responses;
  final List<String> links;
  AssistantIntent(Map<String, dynamic> json)
    : id = json['id'] as String,
      patterns = List<String>.from(json['patterns'] as List),
      responses = List<String>.from(json['responses'] as List),
      links = List<String>.from(json['links'] as List? ?? const []);
}

class AssistantLanguage {
  static Future<void>? _loading;
  static Map<String, AssistantIntent> filipinoIntents = {};
  static Map<String, List<String>> filipinoClinical = {};
  static List<String> filipinoOffTopic = [];
  static List<String> filipinoUnknown = [];
  static Map<String, List<String>> guideIndex = {};
  static Map<String, String> phraseAliases = {};
  static List<String> emergencyPatterns = [];
  static Map<String, List<String>> contextRules = {};
  static Map<String, List<String>> _normalizedContextRules = {};
  static Map<String, List<String>> _lists(Map<String, dynamic> data) =>
      data.map((k, v) => MapEntry(k, List<String>.from(v as List)));
  static Future<dynamic> _json(String path) async =>
      jsonDecode(await rootBundle.loadString('assets/data/nlp/$path'));
  static List<String> responses(AssistantIntent intent, bool fil) => fil
      ? filipinoIntents[intent.id]?.responses ?? intent.responses
      : intent.responses;

  static Map<String, String> aliases = const {};
  static Map<String, List<String>> bodyParts = const {};
  static Map<String, String> bodyPartNames = const {};
  static Map<String, List<String>> injuryTypes = const {};
  static List<AssistantIntent> intents = const [];
  static Map<AssistantIntent, List<String>> _patterns = const {};
  static List<String> offTopic = const [];
  static List<String> unknown = const [];
  static Map<String, List<String>> clinical = const {};

  static Future<void> load() => _loading ??= _load();
  static Future<void> _load() async {
    try {
      aliases = {
        ...Map<String, String>.from(
          await _json('shared/gen_z_slang.json') as Map,
        ),
        ...Map<String, String>.from(
          await _json('shared/vocabulary.json') as Map,
        ),
      };
      phraseAliases = Map<String, String>.from(
        await _json('shared/phrase_aliases.json') as Map,
      );
      emergencyPatterns = List<String>.from(
        await _json('shared/emergency_patterns.json') as List,
      );
      contextRules = _lists(
        Map<String, dynamic>.from(
          await _json('shared/conversation_context.json') as Map,
        ),
      );
      _normalizedContextRules = contextRules.map(
        (key, values) => MapEntry(key, values.map(normalize).toSet().toList()),
      );
      final data = Map<String, dynamic>.from(
        await _json('shared/medical_terms.json') as Map,
      );
      bodyPartNames = Map<String, String>.from(data['bodyPartNames'] as Map);
      bodyParts = _lists(Map<String, dynamic>.from(data['bodyParts'] as Map));
      injuryTypes = _lists(
        Map<String, dynamic>.from(data['injuryTypes'] as Map),
      );
      guideIndex = _lists(
        Map<String, dynamic>.from(
          await _json('shared/guide_index.json') as Map,
        ),
      );
      final en = await _json('english/conversation_intents.json') as List;
      final fil = await _json('filipino/conversation_intents.json') as List;
      intents = en
          .map((v) => AssistantIntent(Map<String, dynamic>.from(v as Map)))
          .toList();
      filipinoIntents = {};
      for (final value in fil) {
        final intent = AssistantIntent(Map<String, dynamic>.from(value as Map));
        filipinoIntents[intent.id] = intent;
      }
      _patterns = {
        for (final intent in intents)
          intent: [
            ...intent.patterns,
            ...?filipinoIntents[intent.id]?.patterns,
          ].map(normalize).where((v) => v.isNotEmpty).toSet().toList(),
      };
      final enTemplates = Map<String, dynamic>.from(
        await _json('english/response_templates.json') as Map,
      );
      final filTemplates = Map<String, dynamic>.from(
        await _json('filipino/response_templates.json') as Map,
      );
      clinical = _lists(
        Map<String, dynamic>.from(enTemplates['clinical'] as Map),
      );
      filipinoClinical = _lists(
        Map<String, dynamic>.from(filTemplates['clinical'] as Map),
      );
      offTopic = List<String>.from(enTemplates['offTopic'] as List);
      unknown = List<String>.from(enTemplates['unknown'] as List);
      filipinoOffTopic = List<String>.from(filTemplates['offTopic'] as List);
      filipinoUnknown = List<String>.from(filTemplates['unknown'] as List);
    } catch (_) {
      _loading = null;
      rethrow;
    }
  }

  static String plain(String text) =>
      text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

  static String normalize(String value) {
    var source = plain(value);
    for (final e in phraseAliases.entries) {
      source = (' $source ').replaceAll(' ${e.key} ', ' ${e.value} ').trim();
    }
    return source
        .split(' ')
        .map((word) {
          if (RegExp(r'^hi+$').hasMatch(word)) return 'hi';
          if (RegExp(
                r'^(?:he+l+o+[ew]*|h[ea]l{1,3}[ou]+[ew]*|h[e3]l{1,3}[o0]+[ew]*)$',
              ).hasMatch(word) ||
              const {
                'helloe',
                'hellow',
                'helo',
                'hallo',
                'hallow',
                'h3ll0',
                'hewwo',
                'henlo',
                'hellu',
                'helloow',
                'hellooow',
              }.contains(word)) {
            return 'hello';
          }
          if (const {
            'hie',
            'hai',
            'hiya',
            'heya',
            'heyy',
            'hiii',
          }.contains(word)) {
            return 'hi';
          }
          if (RegExp(r'^he+y+$').hasMatch(word)) return 'hey';
          if (RegExp(r'^u+h+m+$|^u+m+$|^u+h+$').hasMatch(word)) return 'um';
          if (RegExp(r'^h+m{2,}$').hasMatch(word)) return 'hmm';
          if (RegExp(r'^o+o+$').hasMatch(word)) return 'oo';
          if (RegExp(r'^(ha){2,}$|^(he){2,}$').hasMatch(word)) {
            return 'laughing';
          }
          if (RegExp(r'^o+k+a+y+$').hasMatch(word)) return 'okay';
          if (RegExp(r'^you+$|^yu+$|^u+$').hasMatch(word)) return 'you';
          if (RegExp(r'^thankyou+$|^thanku+$').hasMatch(word)) {
            return 'thank you';
          }
          if (RegExp(r'^tha+n+k+s+$|^thx+$|^ty+$|^tysm+$').hasMatch(word)) {
            return 'thanks';
          }
          if (RegExp(r'^tha+n+k+$').hasMatch(word)) return 'thank';
          if (RegExp(r'^sala+ma+t+$').hasMatch(word)) return 'salamat';
          if (aliases.containsKey(word)) return aliases[word]!;
          final shorter = word.replaceAllMapped(
            RegExp(r'([a-z])\1{2,}'),
            (m) => m[1]!,
          );
          if (shorter != word && aliases.containsKey(shorter)) {
            return aliases[shorter]!;
          }
          if (shorter != word &&
              const {
                'thanks',
                'sorry',
                'please',
                'yes',
                'no',
                'hello',
                'hey',
                'hi',
                'okay',
              }.contains(shorter)) {
            return shorter;
          }
          return word;
        })
        .join(' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String _clean(String text) {
    var value = text;
    final edges = RegExp(
      r'^(?:please|kindly|po|hey mr p wise|mr p wise|hey|hi|hello|by the way|excuse me|excuse|um|hmm)\s+|\s+(?:please|kindly|po|mr p wise|right now|for me|today|thanks|thank you|if you can|if possible)$',
    );
    for (var i = 0; i < 3; i++) {
      final next = value.replaceAll(edges, '').trim();
      if (next == value || next.isEmpty) break;
      value = next;
    }
    return value;
  }

  static bool hasRule(String text, String key) =>
      (_normalizedContextRules[key] ?? const <String>[]).any(
        (p) => ' $text '.contains(' $p '),
      );

  static AssistantIntent? byId(String id) =>
      intents.where((i) => i.id == id).firstOrNull;

  static bool isVersionQuestion(String text) {
    if (!hasRule(text, 'version')) return false;
    final words = text.split(' ');
    if (words.any(
          (w) => const {
            'windows',
            'android',
            'ios',
            'flutter',
            'dart',
            'python',
            'java',
            'chrome',
            'iphone',
            'github',
            'apk',
            'hyperos',
          }.contains(w),
        ) &&
        !words.contains('aidwise')) {
      return false;
    }
    return (hasRule(text, 'app') &&
            hasRule(text, 'question') &&
            !words.any((w) => const {'of', 'ng'}.contains(w))) ||
        RegExp(
          r'\b(?:version|bersyon|release) (?:of|ng) (?:the |this |our |ang |ng )?(?:aidwise|app|application)\b',
        ).hasMatch(text);
  }

  static bool isGratitude(String text) {
    final t = text
        .replaceAll(
          RegExp(
            r'\b(?:that s all|thats all|that is all|that s it|thats it|that is it|all good|i m good|im good|no more questions|nothing else|wala na|yun lang|iyon lang|yan lang|tapos na)\b',
          ),
          ' ',
        )
        .replaceAll(RegExp(r'\b(?:thank|thanks|thx|ty|salamat)\b'), ' thanks ');
    final words = t.trim().split(RegExp(r'\s+'));
    if (!words.contains('thanks') &&
        !RegExp(r'\b(?:appreciate|appreciated)\b').hasMatch(t)) {
      return false;
    }
    if (RegExp(
      r'\b(?:but|however|pero|what|why|when|where|how|paano|bakit|ano|kailan|not|no|hindi|di)\b',
    ).hasMatch(t)) {
      return false;
    }
    return words.every(
      const {
        'thanks',
        'okay',
        'ok',
        'alright',
        'all',
        'right',
        'oh',
        'ah',
        'yes',
        'yeah',
        'yep',
        'well',
        'so',
        'much',
        'very',
        'a',
        'lot',
        'really',
        'you',
        'u',
        'your',
        'for',
        'the',
        'help',
        'helping',
        'me',
        'information',
        'info',
        'explaining',
        'explanation',
        'reply',
        'answer',
        'time',
        'again',
        'buddy',
        'bro',
        'mr',
        'p',
        'wise',
        'mrpwise',
        'aidwise',
        'po',
        'maraming',
        'marami',
        'nang',
        'sa',
        'tulong',
        'pagsagot',
        'paliwanag',
        'ulit',
        'talaga',
        'sobra',
        'appreciate',
        'appreciated',
        'i',
        'it',
        'that',
        'this',
        'kind',
        'of',
        'nice',
        'thank',
        'yo',
        'uu',
        'thankyou',
        'na',
        'rin',
        'din',
        'sayo',
        'iyo',
        'nyo',
        'niyo',
        'boss',
        'sir',
        'maam',
        'ma',
        'am',
        'friend',
        'bestie',
        'sm',
        'big',
        'many',
        'bunch',
        'done',
        'enough',
        'helpful',
        'helped',
        'god',
        'bless',
        'take',
        'care',
        'bye',
        'goodbye',
        'bai',
        'hehe',
        'haha',
        'hehehe',
        'salamat',
        'madami',
        'kayo',
        'ate',
        'kuya',
        'sana',
        'ingat',
        'naman',
        'ako',
        's',
        't',
        'got',
        'understand',
        'understood',
        'clear',
        'perfect',
        'awesome',
        'great',
        'cool',
        'wonderful',
        'sweet',
        'excellent',
        'cheers',
        'cheer',
        'thnks',
        'tnx',
        'tenkyu',
        'thankies',
        'thankie',
        'tysm',
        'mate',
        'dude',
        'love',
        'lots',
        'ur',
        'urself',
      }.contains,
    );
  }

  static String? socialState(String text, List<ChatMessage> history) {
    final words = text.split(' ');
    if (words.length > 15 || words.isEmpty) return null;
    final last = history.reversed.where((m) => !m.fromUser).firstOrNull;
    final prompted =
        last != null && hasRule(normalize(last.text), 'social_question');
    if (!prompted && !hasRule(text, 'social_subject')) return null;
    final allowed = <String>{
      for (final key in [
        'social_positive',
        'social_negative',
        'social_subject',
        'social_modifier',
      ])
        ...?contextRules[key],
      'm',
      's',
      'it',
      'is',
      'going',
      'things',
      'everything',
      'how',
      'about',
      'ikaw',
      'ba',
      'ko',
      'ang',
      'araw',
      'me',
      'could',
      'be',
      'too',
      'well',
      'been',
    };
    if (!words.every(allowed.contains)) return null;
    final negative =
        hasRule(text, 'social_negative') ||
        hasRule(text, 'social_positive') &&
            words.any((w) => const {'not', 'no', 'hindi', 'di'}.contains(w)) &&
            !hasRule(text, 'social_negative');
    if (negative) return 'negative';
    if (hasRule(text, 'social_positive')) return 'positive';
    return null;
  }

  static AssistantIntent? match(
    String normalized, {
    required bool injury,
    bool pending = false,
    bool guideContext = false,
  }) {
    if (!injury && isGratitude(normalized)) return byId('thanks');
    final cleaned = _clean(normalized);
    if (!injury &&
        hasRule(cleaned, 'app_updates') &&
        (hasRule(cleaned, 'app_subject') || cleaned.split(' ').length <= 5) &&
        !RegExp(r'\b(?:windows|flutter|dart|python|chrome|hyperos)\b')
            .hasMatch(cleaned)) {
      return byId('updates');
    }
    if (!injury && isVersionQuestion(cleaned)) return byId('version');
    AssistantIntent? best;
    var bestScore = 0;
    for (final intent in intents) {
      if (pending &&
          const {
            'ack',
            'uncertainty',
            'help',
            'hesitation',
            'misunderstanding',
          }.contains(intent.id)) {
        continue;
      }
      if (guideContext && intent.id == 'misunderstanding') continue;
      for (final phrase in _patterns[intent] ?? const <String>[]) {
        if (phrase.isEmpty) continue;
        var score = 0;
        if (normalized == phrase) {
          score = 1000 + phrase.length;
        } else if (cleaned == phrase) {
          score = 900 + phrase.length;
        } else if (!injury &&
            const {'name_preference', 'offtopic_request'}.contains(intent.id) &&
            (cleaned.startsWith('$phrase ') || cleaned.endsWith(' $phrase'))) {
          score = 500 + phrase.length;
        } else if (!injury &&
            const {
              'creator',
              'website',
              'github',
              'links',
              'about',
              'privacy',
              'capabilities',
              'technology',
            }.contains(intent.id) &&
            phrase.split(' ').length >= 3 &&
            ' $cleaned '.contains(' $phrase ')) {
          score = 300 + phrase.length;
        }
        if (score > bestScore) {
          best = intent;
          bestScore = score;
        }
      }
    }
    if (best != null || injury) return best;
    if (hasRule(cleaned, 'app_subject')) {
      final semantic = <String, String>{
        'app_creator': 'creator',
        'app_privacy': 'privacy',
        'app_scope': 'scope',
        'app_price': 'price',
        'app_info': 'about',
      };
      for (final rule in semantic.entries) {
        if (hasRule(cleaned, rule.key)) return byId(rule.value);
      }
    }
    if (RegExp(
          r'^(?:hello|hi|hey|kumusta|kamusta|musta|good morning|good afternoon|good evening|magandang umaga|magandang hapon|magandang gabi)(?: |$)',
        ).hasMatch(normalized) &&
        !RegExp(
          r'\b(?:what|where|why|when|how|who|which|can|could|would|paano|ano|bakit|sino|kailan|saan|help|tulong|injury|sakit)\b',
        ).hasMatch(normalized)) {
      return byId('greeting');
    }
    if (RegExp(
      r'^(?:that s all|thats all|that is all|that s it|thats it|nothing else|no more questions|yun lang|iyon lang|wala na)(?: |$)',
    ).hasMatch(normalized)) {
      return byId('farewell');
    }
    if (pending || guideContext) return null;
    final words = cleaned.split(' ');
    if (words.length > 8 || words.isEmpty) return null;
    final fuzzy = <AssistantIntent>{};
    for (final intent in intents) {
      if (!const {
        'greeting',
        'how_are_you',
        'thanks',
        'farewell',
        'apology',
        'hesitation',
        'ack',
        'identity',
        'availability',
        'help',
      }.contains(intent.id)) {
        continue;
      }
      for (final phrase in _patterns[intent] ?? const <String>[]) {
        final expected = phrase.split(' ');
        if (expected.length != words.length) continue;
        var edits = 0;
        var valid = true;
        for (var i = 0; i < words.length; i++) {
          if (words[i] == expected[i]) continue;
          if (++edits > 1 ||
              words[i].length < 5 ||
              expected[i].length < 5 ||
              !oneEdit(words[i], expected[i])) {
            valid = false;
            break;
          }
        }
        if (valid && edits == 1) fuzzy.add(intent);
      }
    }
    return fuzzy.length == 1 ? fuzzy.first : null;
  }

  static bool oneEdit(String a, String b) {
    if (a == b || (a.length - b.length).abs() > 1) return false;
    if (a.length == b.length) {
      final differences = <int>[];
      for (var i = 0; i < a.length; i++) {
        if (a[i] != b[i]) differences.add(i);
        if (differences.length > 2) return false;
      }
      if (differences.length == 1) return true;
      if (differences.length != 2) return false;
      final i = differences[0];
      final j = differences[1];
      return j == i + 1 && a[i] == b[j] && a[j] == b[i];
    }
    final shorter = a.length < b.length ? a : b;
    final longer = a.length < b.length ? b : a;
    var i = 0;
    while (i < shorter.length && shorter[i] == longer[i]) {
      i++;
    }
    return shorter.substring(i) == longer.substring(i + 1);
  }

  static String choose(
    List<String> variants,
    List<ChatMessage> history, {
    String? topic,
  }) {
    if (variants.isEmpty) return 'Could you explain what you mean?';
    String render(String s) => s
        .replaceAll('{topic}', topic ?? 'that topic')
        .replaceAll('{version}', kAppVersion);
    final recent = history.reversed.where((m) => !m.fromUser).toList();
    var best = variants.first;
    var bestDistance = -1;
    for (final variant in variants) {
      final rendered = render(variant);
      final index = recent.indexWhere((m) {
        if (topic == null) {
          return m.text == rendered ||
              m.text.startsWith('$rendered\n\n') ||
              m.text.startsWith('Hi! $rendered\n\n') ||
              m.text.startsWith('Kumusta! $rendered\n\n');
        }
        final pieces = variant.split('{topic}');
        final left = pieces.first;
        final right = pieces.length > 1 ? pieces.last : '';
        return m.text.startsWith(left) && m.text.endsWith(right);
      });
      final distance = index < 0 ? recent.length + 1 : index;
      if (distance > bestDistance) {
        bestDistance = distance;
        best = variant;
      }
    }
    return render(best);
  }

  static String? unknownTopic(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'[\u0000-\u001f]'), ' ');
    final match = RegExp(
      r"^(?:(?:hey|hello|hi|please)[, ]+)?(?:what (?:is|are|does|do|was|were)|what['’]s|whats|who (?:is|are|was|were)|who['’]s|tell me about|do you know about|do you know|have you heard of|can you explain|define|explain|ano (?:ang|yung)|sino (?:ang|si))\s+(.+?)[?!. ]*$",
      caseSensitive: false,
    ).firstMatch(cleaned);
    if (match == null) return null;
    final subject = match[1]!.trim();
    if (subject.isEmpty ||
        subject.length > 72 ||
        RegExp(
          r'https?://|@|[\d]{5,}|[<>]',
          caseSensitive: false,
        ).hasMatch(subject)) {
      return null;
    }
    return subject;
  }
}
