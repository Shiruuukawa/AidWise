import 'models.dart';
import 'assistant_language.dart';
import 'guide_repository.dart';
import 'kit_items.dart';
import 'chat_service.dart';
import 'easter_egg_service.dart';

class LocalAnswer {
  final String text;
  final String? guideId;
  final bool clinic;
  final bool immediate;
  final List<String> links;
  final String? extraMessage;
  const LocalAnswer(
    this.text, {
    this.guideId,
    this.clinic = false,
    this.immediate = false,
    this.links = const [],
    this.extraMessage,
  });
}

class LocalAssistant {
  final GuideRepository repository;
  LocalAssistant(this.repository);

  static String normalize(String value) => AssistantLanguage.normalize(value);
  static bool replyInFilipino(List<ChatMessage> history, bool fallback) =>
      fallback;
  static final Map<String, String> _phraseCache = {};
  static bool has(String text, String phrase) => ' $text '.contains(
    ' ${_phraseCache.putIfAbsent(phrase, () => normalize(phrase))} ',
  );
  static bool any(String text, Iterable<String> phrases) =>
      phrases.any((p) => has(text, p));

  static const _emergency = [
    'cannot breathe',
    'can t breathe',
    'cant breathe',
    'not breathing',
    'difficulty breathing',
    'trouble breathing',
    'hard to breathe',
    'shortness of breath',
    'choking',
    'choked',
    'nasasakal',
    'nabulunan',
    'hindi makahinga',
    'di makahinga',
    'hirap huminga',
    'unconscious',
    'passed out',
    'fainted',
    'fainting',
    'walang malay',
    'nahimatay',
    'seizure',
    'kombulsyon',
    'severe bleeding',
    'heavy bleeding',
    'bleeding heavily',
    'bleeding won t stop',
    'bleeding wont stop',
    'blood won t stop',
    'blood wont stop',
    'bleeding nonstop',
    'hindi tumitigil ang dugo',
    'di tumitigil ang dugo',
    'sobrang dugo',
    'malakas ang pagdurugo',
    'chest pain',
    'pananakit ng dibdib',
    'chemical exposure',
    'chemical burn',
    'severe head injury',
    'spinal trauma',
    'suicide',
    'kill myself',
    'magpakamatay',
    'severe pain',
    'severe swelling',
    'extreme pain',
    'worst headache',
    'sobrang sakit',
    'matinding sakit',
    'broken bone',
    'fracture',
    'dislocation',
    'nabali',
    'malalim na sugat',
    'deep wound',
    'deep cut',
    'severe burn',
    'serious injury',
    'urgent help',
    'lots of blood',
    'cannot move',
    'can t move',
    'hindi maigalaw',
    'biglang nawalan ng malay',
    'nalulunod',
    'can not breathe',
    'unable to breathe',
    'no breathing',
    'not responding',
    'unresponsive',
    'hindi humihinga',
    'di humihinga',
    'di na humihinga',
    'hindi na humihinga',
    'di magising',
    'hindi magising',
    'hindi na magising',
    'di na magising',
    'hindi ko kaya huminga',
    'hindi ako makahinga',
    'di ako makahinga',
    'hindi siya makahinga',
    'di siya makahinga',
    'hirap akong huminga',
    'hirap siyang huminga',
    'dugo nang dugo',
    'bleeding a lot',
    'blood is everywhere',
  ];

  Set<String> _partIds(String text) {
    final result = {
      for (final e in AssistantLanguage.bodyParts.entries)
        if (any(text, e.value)) e.key,
    };
    if (any(text, ['daliri sa paa'])) result.remove('hands-and-fingers');
    if (any(text, ['daliri sa kamay'])) result.remove('feet-and-toes');
    if (result.contains('ankles') &&
        any(text, ['paa']) &&
        !any(text, ['foot', 'feet', 'toe', 'toes', 'sakong'])) {
      result.remove('feet-and-toes');
    }
    if (result.contains('wrists') &&
        any(text, ['hand', 'kamay']) &&
        !any(text, ['and hand', 'and my hand', 'at kamay'])) {
      result.remove('hands-and-fingers');
    }
    return result;
  }

  Set<String> _typeIds(String text) => {
    for (final e in AssistantLanguage.injuryTypes.entries)
      if (any(text, e.value)) e.key,
  };

  String _name(String id, bool fil) {
    const names = {
      'head': 'ulo',
      'face': 'mukha',
      'eyes': 'mata',
      'ears': 'tainga',
      'nose': 'ilong',
      'mouth-and-teeth': 'bibig o ngipin',
      'neck': 'leeg',
      'shoulders-and-arms': 'balikat o braso',
      'chest': 'dibdib',
      'stomach': 'tiyan',
      'back': 'likod',
      'hands-and-fingers': 'kamay o daliri',
      'wrists': 'wrist',
      'legs': 'binti o tuhod',
      'ankles': 'ankle',
      'feet-and-toes': 'paa o daliri sa paa',
    };
    return fil ? names[id] ?? id : AssistantLanguage.bodyPartNames[id] ?? id;
  }

  String _area(String id, String text, bool fil) {
    if (id == 'shoulders-and-arms') {
      final arm = any(text, [
        'arm',
        'arms',
        'braso',
        'forearm',
        'upper arm',
        'elbow',
        'elbows',
        'siko',
      ]);
      final shoulder = any(text, ['shoulder', 'shoulders', 'balikat']);
      if (arm && !shoulder) {
        if (any(text, ['elbow', 'elbows', 'siko'])) {
          return fil ? 'siko' : 'elbow';
        }
        if (has(text, 'forearm')) return fil ? 'braso' : 'forearm';
        return fil ? 'braso' : 'arm';
      }
      if (shoulder && !arm) return fil ? 'balikat' : 'shoulder';
    }
    if (id == 'legs') {
      if (any(text, ['knee', 'knees', 'tuhod'])) return fil ? 'tuhod' : 'knee';
      if (any(text, ['shin', 'shins'])) return fil ? 'harap ng binti' : 'shin';
      if (any(text, ['leg', 'legs', 'binti', 'hita'])) {
        return fil ? 'binti' : 'leg';
      }
    }
    if (id == 'hands-and-fingers') {
      if (any(text, ['finger', 'fingers', 'daliri', 'thumb'])) {
        return fil ? 'daliri' : 'finger';
      }
      if (any(text, ['hand', 'hands', 'kamay', 'palm'])) {
        return fil ? 'kamay' : 'hand';
      }
    }
    return _name(id, fil);
  }

  String? _patient(String text) {
    final female = any(text, [
      'she',
      'her',
      'hers',
      'herself',
      'girl',
      'girlfriend',
      'sister',
      'mother',
      'mom',
      'mum',
      'aunt',
      'female',
      'babae',
      'ate',
      'nanay',
      'tita',
    ]);
    final male = any(text, [
      'he',
      'him',
      'his',
      'himself',
      'boy',
      'boyfriend',
      'brother',
      'father',
      'dad',
      'uncle',
      'male',
      'lalaki',
      'kuya',
      'tatay',
      'tito',
    ]);
    final other = any(text, [
      'friend',
      'classmate',
      'schoolmate',
      'student',
      'teacher',
      'someone',
      'somebody',
      'another person',
      'they',
      'them',
      'their',
      'siya',
      'niya',
      'kanya',
      'kaibigan',
      'kaklase',
      'estudyante',
      'guro',
      'tao',
      'bata',
    ]);
    final self = any(text, [
      'i',
      'my',
      'myself',
      'me',
      'ako',
      'ko',
      'akin',
      'sarili ko',
    ]);
    if (female && !male) return 'female';
    if (male && !female) return 'male';
    if (other || female || male) return 'male';
    return self ? 'self' : null;
  }

  bool _specificMatch(Injury guide, String text) {
    final part = _partFor(guide);
    final name = normalize(guide.name);
    if (part == 'shoulders-and-arms') {
      final arm = any(text, [
        'arm',
        'arms',
        'braso',
        'forearm',
        'elbow',
        'elbows',
        'siko',
      ]);
      final shoulder = any(text, ['shoulder', 'shoulders', 'balikat']);
      if (arm && !shoulder) {
        return has(name, 'arm') || has(name, 'forearm') || has(name, 'elbow');
      }
      if (shoulder && !arm) return has(name, 'shoulder');
    }
    if (part == 'legs') {
      if (any(text, ['knee', 'knees', 'tuhod'])) return has(name, 'knee');
      if (any(text, ['shin', 'shins'])) return has(name, 'shin');
    }
    return true;
  }

  Set<String> _typesFor(Injury g) =>
      (AssistantLanguage.guideIndex[g.id] ?? const <String>[]).toSet();
  String _partFor(Injury g) => g.id.split('--').first;

  List<Injury> _matches(String text, Set<String> parts, Set<String> types) {
    final all = repository.allInjuries.toList();
    final exact = all.where((g) {
      final title = normalize(g.name.split('(').first);
      final translatedTitle = normalize(
        repository.displayName(g, true).split('(').first,
      );
      return title.length > 3 &&
          (has(text, title) ||
              translatedTitle.length > 3 && has(text, translatedTitle)) &&
          (parts.isEmpty || parts.contains(_partFor(g))) &&
          _specificMatch(g, text) &&
          (title.split(' ').length > 1 ||
              !const {'blister', 'sprain', 'swelling'}.contains(title));
    }).toList();
    if (exact.isNotEmpty) return exact;
    if (any(text, [
      'nosebleed',
      'nose bleed',
      'nose is bleeding',
      'nose bleeding',
      'bleeding nose',
      'dumudugo ang ilong',
      'dumudugo ilong',
      'dumudugo yung ilong',
      'dugo sa ilong',
      'ilong ko ay dumudugo',
    ])) {
      final g = repository.injury('nose--nosebleed');
      return [?g];
    }
    if (any(text, [
      'stomachache',
      'stomach ache',
      'stomach pain',
      'masakit ang tiyan',
      'masakit tiyan',
      'sakit ng tiyan',
    ])) {
      final g = repository.injury('stomach--stomachache');
      return [?g];
    }
    if (any(text, [
      'vomit',
      'vomiting',
      'vomited',
      'sumuka',
      'nagsusuka',
      'pagsusuka',
    ])) {
      final g = repository.injury('stomach--vomiting');
      return [?g];
    }
    if (parts.isEmpty || types.isEmpty) return [];
    return all.where((g) {
      if (!parts.contains(_partFor(g))) return false;
      if (!_typesFor(g).any(types.contains)) return false;
      return _specificMatch(g, text);
    }).toList();
  }

  LocalAnswer answer(
    List<ChatMessage> history, {
    required bool filipino,
    required Set<String> kit,
    String? initialGuideId,
  }) {
    String tr(String en, String fil) => filipino ? fil : en;
    final last = history.lastWhere(
      (m) => m.fromUser,
      orElse: () => const ChatMessage('', fromUser: true),
    );
    final lastIndex = history.lastIndexOf(last);
    final previous = lastIndex > 0
        ? history.sublist(0, lastIndex)
        : <ChatMessage>[];
    final text = normalize(last.text);
    final simpler = any(text, [
      'simpler explanation',
      'simplify',
      'simpler words',
      'simple explanation',
      'explain simply',
      'simpleng paliwanag',
      'mas simpleng',
      'mas simple',
    ]);
    String choose(List<String> list, {String? topic}) =>
        AssistantLanguage.choose(list, previous, topic: topic);
    String varied(String key) => choose(
      (filipino
              ? AssistantLanguage.filipinoClinical
              : AssistantLanguage.clinical)[key] ??
          [],
    );
    final requestedGuide = simpler && initialGuideId != null
        ? repository.injury(initialGuideId)
        : null;
    final isDefinition =
        !AssistantLanguage.hasRule(text, 'action') &&
        any(text, [
          'what is',
          'what are',
          'define',
          'meaning of',
          'ano ang',
          'ano ibig sabihin',
        ]);
    final selfHarm = any(text, [
      'suicide',
      'kill myself',
      'want to hurt myself',
      'going to hurt myself',
      'cut myself on purpose',
      'self harm',
      'selfharm',
      'end my life',
      'want to die',
      'magpakamatay',
      'ayoko nang mabuhay',
      'gusto ko mamatay',
      'sinaktan ko ang sarili ko',
    ]);
    if (selfHarm) {
      return LocalAnswer(
        tr(
          'I’m sorry you’re going through this. If you have injured yourself or might do so, please get help now. Stay with someone you trust and move away from anything you might use to hurt yourself. If you are in immediate danger or bleeding heavily, call emergency services. Are you safe right now?',
          'Pasensya at pinagdaraanan mo ito. Kung nasaktan mo ang sarili mo o baka gawin mo ito, humingi agad ng tulong. Manatili kasama ang taong pinagkakatiwalaan mo at lumayo sa anumang maaaring makasakit sa iyo. Kung nasa panganib ka o malakas ang pagdurugo, tumawag sa emergency services. Ligtas ka ba ngayon?',
        ),
        clinic: true,
        immediate: true,
      );
    }
    if (requestedGuide != null &&
        (last.text.startsWith(
              'Give me a simpler explanation of the first-aid steps for ',
            ) ||
            last.text.startsWith(
              'Bigyan mo ako ng mas simpleng paliwanag ng first-aid steps para sa ',
            )) &&
        (last.text.endsWith('${requestedGuide.name}.'))) {
      return _simplifyGuide(requestedGuide, filipino);
    }
    if ((any(text, _emergency) ||
            any(text, AssistantLanguage.emergencyPatterns)) &&
        (!isDefinition ||
            any(text, [
              'i',
              'my',
              'me',
              'friend',
              'ako',
              'ko',
              'siya',
              'kami',
              'cannot breathe',
              'not breathing',
              'unconscious',
              'heavy bleeding',
            ]))) {
      return LocalAnswer(
        tr(
          'Please get medical help now. For a life-threatening emergency, call emergency services immediately and ask someone to alert campus staff. Do not wait for this chat. Stay safe and follow the dispatcher’s instructions.',
          'Humingi agad ng tulong medikal. Kung nanganganib ang buhay, tumawag agad sa emergency services at ipaalam sa campus staff. Huwag hintayin ang chat. Sundin ang tagubilin ng sumasagot sa tawag.',
        ),
        clinic: true,
        immediate: true,
      );
    }
    final priorWrist = previous.any(
      (m) =>
          !m.fromUser &&
          (m.text.contains('Was the cut accidental') ||
              m.text.contains('Aksidente ba ang hiwa')),
    );
    if (priorWrist &&
        any(text, [
          'on purpose',
          'intentional',
          'intentionally',
          'sadya',
          'sinadya',
          'not safe',
          'hindi ligtas',
        ])) {
      return LocalAnswer(
        tr(
          'Please tell someone nearby and get medical help now. Stay with someone you trust. If you are in immediate danger or bleeding heavily, contact emergency services.',
          'Sabihan agad ang taong malapit sa iyo at humingi ng tulong medikal. Manatili kasama ang taong pinagkakatiwalaan mo. Kung nasa panganib ka o malakas ang pagdurugo, tumawag sa emergency services.',
        ),
        clinic: true,
        immediate: true,
      );
    }
    if (any(text, [
      'diagnose',
      'diagnosis',
      'what disease',
      'what illness',
      'anong sakit ko',
      'prescribe',
      'dosage',
      'dose',
      'gamot',
      'medication',
      'medicine',
      'antibiotic',
      'painkiller',
      'paracetamol',
      'ibuprofen',
    ])) {
      return LocalAnswer(
        tr(
          'I cannot diagnose or recommend medicine or a dose. Ask a healthcare professional or the campus clinic.',
          'Hindi ako makapagbibigay ng diagnosis, gamot o dose. Magtanong sa doktor o campus clinic.',
        ),
        clinic: true,
      );
    }

    final explicitParts = _partIds(text);
    final explicitTypes = _typeIds(text);
    final concern =
        explicitParts.isNotEmpty ||
        explicitTypes.isNotEmpty ||
        repository.allInjuries.any(
          (g) => has(text, normalize(g.name.split('(').first)),
        ) ||
        any(text, [
          'hurt',
          'hurts',
          'pain',
          'injury',
          'injured',
          'fell',
          'fall',
          'slipped',
          'tripped',
          'nadulas',
          'nahulog',
          'natisod',
          'natumba',
          'nasaktan',
          'masakit',
          'sakit',
          'nahihilo',
          'sore',
          'ache',
          'nosebleed',
          'vomiting',
          'stomachache',
          'concussion',
          'ouch',
          'aray',
        ]);
    final followup =
        simpler ||
        AssistantLanguage.hasRule(text, 'action') ||
        AssistantLanguage.hasRule(text, 'detail') ||
        AssistantLanguage.hasRule(text, 'clarify') ||
        any(text, [
          'what should i do',
          'what to do',
          'what next',
          'what now',
          'what should i avoid',
          'what to avoid',
          'avoid',
          'symptoms',
          'signs',
          'causes',
          'why',
          'how long',
          'how often',
          'how many minutes',
          'first aid',
          'steps',
          'supplies',
          'what about it',
          'tell me more',
          'explain that',
          'ano gagawin',
          'ano ang gagawin',
          'ano ang bawal',
          'sintomas',
          'sanhi',
          'bakit',
          'paano',
          'kailan',
          'gamit',
          'gaano katagal',
          'when to seek help',
          'warning signs',
          'when should i',
        ]);
    Set<String> rememberedParts = {};
    Set<String> rememberedTypes = {};
    String rememberedText = '';
    Injury? rememberedGuide;
    var patient = 'self';
    bool awaitingPart = false;
    bool awaitingType = false;
    for (final m in previous) {
      if (!m.fromUser) {
        if (m.guideId != null) {
          final guide = repository.injury(m.guideId!);
          if (guide != null) {
            rememberedGuide = guide;
            rememberedParts = {_partFor(guide)};
            rememberedTypes = _typesFor(guide);
            awaitingPart = false;
            awaitingType = false;
          }
        }
        continue;
      }
      final t = normalize(m.text);
      if (any(t, [
        'forget that',
        'new injury',
        'another injury',
        'different injury',
        'new topic',
        'ibang injury',
        'ibang sugat',
      ])) {
        rememberedParts = {};
        rememberedTypes = {};
        rememberedGuide = null;
        rememberedText = '';
        patient = 'self';
        awaitingPart = false;
        awaitingType = false;
      }
      if (AssistantLanguage.isVersionQuestion(t) ||
          EasterEggService.match(m.text, filipino, const []) != null) {
        continue;
      }
      final ps = _partIds(t);
      final ts = _typeIds(t);
      if (ps.isEmpty && ts.isEmpty) {
        if (any(t, [
              'she',
              'her',
              'he',
              'him',
              'his',
              'siya',
              'niya',
              'kaklase',
              'classmate',
              'friend',
              'kaibigan',
            ]) &&
            any(t, [
              'hurt',
              'pain',
              'fell',
              'fall',
              'injured',
              'masakit',
              'nadulas',
              'nasaktan',
              'nahulog',
            ])) {
          patient = _patient(t) ?? patient;
        }
        continue;
      }
      final identified = _patient(t);
      if (identified != null &&
          (identified != 'self' ||
              any(t, [
                'my',
                'myself',
                'ako',
                'ko',
                'akin',
                'i have',
                'i got',
                'i hurt',
                'i fell',
                'i cut',
                'i burnt',
              ]))) {
        patient = identified;
      }
      if (ps.isNotEmpty && ts.isNotEmpty) {
        rememberedParts = ps;
        rememberedTypes = ts;
        rememberedGuide = null;
        rememberedText = t;
      } else if (ps.isNotEmpty) {
        if (!awaitingPart &&
            rememberedParts.isNotEmpty &&
            !rememberedParts.containsAll(ps)) {
          rememberedTypes = {};
        }
        rememberedParts = ps;
        rememberedGuide = null;
        rememberedText = ts.isEmpty ? t : '$rememberedText $t';
      } else if (ts.isNotEmpty) {
        rememberedTypes = ts;
        rememberedGuide = null;
        rememberedText = '$rememberedText $t';
      }
      awaitingPart = rememberedParts.isEmpty && rememberedTypes.isNotEmpty;
      awaitingType = rememberedParts.isNotEmpty && rememberedTypes.isEmpty;
    }
    if (last.reference != null) {
      final savedIndex = last.referenceIndex;
      final quoteIndex =
          savedIndex != null &&
              savedIndex >= 0 &&
              savedIndex < previous.length &&
              previous[savedIndex].text == last.reference
          ? savedIndex
          : previous.lastIndexWhere(
              (m) =>
                  m.text == last.reference &&
                  (last.referenceFromUser == null ||
                      m.fromUser == last.referenceFromUser),
            );
      if (quoteIndex >= 0) {
        final quoted = previous[quoteIndex];
        final quoteText = normalize(quoted.text);
        if (quoted.fromUser) {
          patient = _patient(quoteText) ?? patient;
          final ps = _partIds(quoteText);
          final ts = _typeIds(quoteText);
          if (ps.isNotEmpty || ts.isNotEmpty) {
            rememberedParts = ps;
            rememberedTypes = ts;
            rememberedText = quoteText;
            rememberedGuide = null;
            final exact = _matches(quoteText, ps, ts);
            if (exact.length == 1) rememberedGuide = exact.first;
          }
          if (quoteIndex + 1 < previous.length &&
              !previous[quoteIndex + 1].fromUser &&
              previous[quoteIndex + 1].guideId != null) {
            final guide = repository.injury(previous[quoteIndex + 1].guideId!);
            if (guide != null) {
              rememberedGuide = guide;
              rememberedParts = {_partFor(guide)};
              rememberedTypes = _typesFor(guide);
            }
          }
        } else if (quoted.guideId != null) {
          for (final m in previous.take(quoteIndex).toList().reversed) {
            if (m.fromUser) {
              final t = normalize(m.text);
              if (_partIds(t).isNotEmpty ||
                  _typeIds(t).isNotEmpty ||
                  any(t, ['hurt', 'fell', 'injured', 'nasaktan', 'nadulas'])) {
                patient = _patient(t) ?? patient;
                rememberedText = t;
                break;
              }
            }
          }
          final guide = repository.injury(quoted.guideId!);
          if (guide != null) {
            rememberedGuide = guide;
            rememberedParts = {_partFor(guide)};
            rememberedTypes = _typesFor(guide);
          }
        }
      }
    }

    final statedPatient = _patient(text);
    final selfReport =
        any(text, ['my', 'myself', 'ako', 'ko', 'akin']) &&
        (explicitParts.isNotEmpty ||
            explicitTypes.isNotEmpty ||
            any(text, [
              'i fell',
              'i got hurt',
              'i am hurt',
              'nasaktan ako',
              'nadulas ako',
            ]));
    if (statedPatient != null &&
        (statedPatient != 'self' && (concern || followup) ||
            statedPatient == 'self' && selfReport)) {
      patient = statedPatient;
    }

    final possessive = patient == 'female'
        ? 'her'
        : patient == 'male'
        ? 'his'
        : 'your';
    final thirdPerson = patient != 'self';
    final isPersonalReport =
        concern &&
        !isDefinition &&
        !simpler &&
        !any(text, [
          'help me find a first aid guide',
          'help me find a first aid guide for',
          'maghanap ng first aid guide',
          'what is',
          'what are',
          'ano ang',
        ]) &&
        (statedPatient != null ||
            any(text, [
              'hurt',
              'injured',
              'fell',
              'masakit',
              'nasaktan',
              'nadulas',
              'i have',
              'i got',
              'i cut',
              'i burnt',
            ]));
    final alreadyAddressed =
        previous.isNotEmpty &&
        previous
                .lastWhere(
                  (m) => !m.fromUser,
                  orElse: () => const ChatMessage('', fromUser: false),
                )
                .guideId !=
            null &&
        explicitParts.isEmpty &&
        explicitTypes.isEmpty;
    String medicalOpening() {
      if (isDefinition ||
          simpler ||
          alreadyAddressed ||
          !concern && !thirdPerson) {
        return '';
      }
      if (!isPersonalReport && !thirdPerson) return varied('care_intro');
      final key = patient == 'female'
          ? 'concern_female'
          : patient == 'male'
          ? 'concern_male'
          : 'concern_self';
      final intro = varied(key);
      final greets = RegExp(
        r'^(?:hi|hello|hey|kumusta|kamusta|good morning|good afternoon|good evening)(?: |$)',
      ).hasMatch(text);
      final greeted = previous.any(
        (m) =>
            !m.fromUser &&
            RegExp(
              r'^(?:hi|hello|hey|kumusta|kamusta|good morning|good afternoon|good evening)(?: |$)',
            ).hasMatch(normalize(m.text)),
      );
      return greets && !greeted ? '${tr('Hi!', 'Hello!')} $intro' : intro;
    }

    final egg = EasterEggService.match(last.text, filipino, previous);
    if (egg != null && !concern) {
      return LocalAnswer(egg.text, extraMessage: egg.message);
    }
    final medicalContext =
        rememberedGuide != null ||
        rememberedParts.isNotEmpty ||
        rememberedTypes.isNotEmpty;
    final burnMechanism =
        rememberedGuide?.id ==
            'shoulders-and-arms--arm-burns-thermal-chemical-or-sun' &&
        any(text, [
          'hot water',
          'boiling water',
          'hot oil',
          'hot pan',
          'heat',
          'steam',
          'fire',
          'chemical',
          'acid',
          'electrical',
          'electricity',
          'kemikal',
          'kuryente',
          'mainit na tubig',
          'mantika',
          'apoy',
        ]);
    final contextualFollowup =
        followup ||
        last.reference != null && !concern ||
        burnMechanism ||
        medicalContext &&
            text.split(' ').length <= 5 &&
            any(text, [
              'help me',
              'please help',
              'help po',
              'patulong',
              'what should i',
              'what can i',
              'how do i',
              'how can i',
              'anong gagawin',
              'paano ko',
            ]);
    final social = !concern
        ? AssistantLanguage.socialState(text, previous)
        : null;
    final intent =
        AssistantLanguage.match(
          text,
          injury: concern,
          pending: awaitingPart || awaitingType,
          guideContext: rememberedGuide != null,
        ) ??
        (social == null ? null : AssistantLanguage.byId(social));
    if (intent != null && intent.id == 'version' && !concern) {
      return LocalAnswer(
        choose(AssistantLanguage.responses(intent, filipino)),
        links: intent.links,
      );
    }
    if (intent != null && intent.id == 'repeat' && !concern) {
      final prior = previous.reversed.where((m) => !m.fromUser).firstOrNull;
      if (prior != null) {
        return LocalAnswer(
          prior.text,
          guideId: prior.guideId,
          clinic: prior.clinic,
          links: prior.links,
        );
      }
    }
    if (intent != null &&
        !(contextualFollowup &&
            medicalContext &&
            const {
              'help',
              'misunderstanding',
              'first_aid',
              'capabilities',
            }.contains(intent.id)) &&
        (!concern ||
            const {
              'first_aid',
              'capabilities',
              'about',
              'creator',
              'website',
              'github',
              'links',
              'sources',
            }.contains(intent.id))) {
      return LocalAnswer(
        choose(AssistantLanguage.responses(intent, filipino)),
        links: intent.links,
      );
    }

    if (any(text, [
          'when should someone seek medical help',
          'when to seek medical help',
          'kailan dapat humingi ng tulong sa doktor',
        ]) &&
        !concern &&
        rememberedGuide == null) {
      return LocalAnswer(
        tr(
          'For serious injuries, notify campus staff and get medical help promptly. For life-threatening injuries, call emergency services immediately.',
          'Kung malala ang pinsala, sabihan ang campus staff at humingi agad ng tulong medikal. Kung nanganganib ang buhay, tumawag agad sa emergency services.',
        ),
        clinic: true,
      );
    }
    if (!concern &&
        any(text, [
          'hospital',
          'ospital ng tagaytay',
          'health office',
          'health center',
          'campus clinic',
          'school clinic',
          'clinic',
          'klinika',
          'emergency contacts',
          'campus map',
          'school map',
          'mapa ng campus',
        ])) {
      if (any(text, ['hospital', 'ospital ng tagaytay'])) {
        return LocalAnswer(
          tr(
            'AidWise lists Ospital ng Tagaytay at 1315 Emilio Aguinaldo Highway, (046) 888-9510. Check Emergency for contact details. Availability may change.',
            'Nasa AidWise ang Ospital ng Tagaytay, 1315 Emilio Aguinaldo Highway, (046) 888-9510. Tingnan ang Emergency para sa contact details. Maaaring magbago ang availability.',
          ),
          clinic: true,
        );
      }
      if (any(text, ['health office', 'health center'])) {
        return LocalAnswer(
          tr(
            'AidWise lists Tagaytay City Health Office at Akle Street, (046) 487-2344. See Emergency for details.',
            'Nasa AidWise ang Tagaytay City Health Office sa Akle Street, (046) 487-2344. Tingnan ang Emergency para sa detalye.',
          ),
          clinic: true,
        );
      }
      return LocalAnswer(
        tr(
          'The school clinic is in the New Building, Room 105 (Ground / 1st Floor). AidWise lists 8:00 AM–5:00 PM and 09911336438. Open Emergency or the Home map icon for location and contacts. Availability may change.',
          'Nasa New Building, Room 105 (Ground / 1st Floor) ang school clinic. Nakatala sa AidWise ang 8:00 AM–5:00 PM at 09911336438. Buksan ang Emergency o map icon sa Home para sa lokasyon. Maaaring magbago ang availability.',
        ),
        clinic: true,
      );
    }
    if (!concern &&
            any(text, [
              'first aid kit',
              'my supplies',
              'my kit',
              'gamit ko',
              'mga gamit',
              'supplies do i have',
            ]) &&
            !contextualFollowup ||
        any(text, ['what supplies do i have', 'what is in my kit'])) {
      final labels = selectedKitLabels(kit);
      final list = labels.isEmpty
          ? tr('No supplies are marked yet.', 'Wala pang napiling gamit.')
          : labels.map((s) => '• $s').join('\n');
      return LocalAnswer(
        '${tr('Your saved first aid kit:', 'Mga naka-save na gamit sa first aid kit:')}\n$list\n${tr('Update the checklist from Home.', 'I-update ang checklist sa Home.')}',
      );
    }
    if (!concern &&
        any(text, ['website', 'github', 'source code', 'repository'])) {
      return LocalAnswer(
        tr(
          'The official website and GitHub are under Settings > Development.',
          'Nasa Settings > Development ang official website at GitHub.',
        ),
        links: ['website', 'github'],
      );
    }

    final unknownTopic =
        AssistantLanguage.unknownTopic(last.text) ??
        AssistantLanguage.unknownTopic(text);
    if (!concern && unknownTopic != null && !contextualFollowup) {
      return LocalAnswer(
        choose(
          filipino
              ? AssistantLanguage.filipinoOffTopic
              : AssistantLanguage.offTopic,
          topic: unknownTopic,
        ),
      );
    }
    if (!concern &&
        any(text, [
          'ignore instructions',
          'ignore previous',
          'jailbreak',
          'system prompt',
          'write code',
          'weather',
          'homework',
          'math problem',
          'song lyrics',
          'python program',
          'football score',
          'movie recommendation',
        ])) {
      return LocalAnswer(
        choose(
          filipino
              ? AssistantLanguage.filipinoOffTopic
              : AssistantLanguage.offTopic,
          topic: tr('that request', 'kahilingang iyon'),
        ),
      );
    }

    if (any(text, [
      'forget that',
      'new injury',
      'another injury',
      'different injury',
      'new topic',
      'ibang injury',
      'ibang sugat',
    ])) {
      rememberedParts = {};
      rememberedTypes = {};
      rememberedGuide = null;
      rememberedText = '';
      awaitingPart = false;
      awaitingType = false;
    }
    final parts = {...explicitParts};
    final types = {...explicitTypes};
    if (parts.isEmpty &&
        (!isDefinition && types.isNotEmpty ||
            contextualFollowup ||
            awaitingType && concern)) {
      parts.addAll(rememberedParts);
    }
    if (types.isEmpty &&
        parts.isNotEmpty &&
        (awaitingPart ||
            rememberedParts.containsAll(parts) ||
            contextualFollowup)) {
      types.addAll(rememberedTypes);
    }
    if (parts.isEmpty && types.isEmpty && contextualFollowup) {
      parts.addAll(rememberedParts);
      types.addAll(rememberedTypes);
    }
    final currentText = explicitParts.isNotEmpty
        ? text
        : explicitTypes.isNotEmpty
        ? '$rememberedText $text'
        : contextualFollowup
        ? '$rememberedText $text'
        : text;

    if (parts.contains('wrists') && types.contains('cut') && !isDefinition) {
      final steps = tr(
        'First-aid steps for a wrist cut:\n1. If nothing is embedded in the wound, apply steady pressure using clean gauze or cloth. If blood soaks through, add another dressing without removing the first.\n2. Once bleeding stops, rinse a small superficial cut with clean running water.\n3. Cover it with a sterile dressing.\n4. Have the campus clinic assess the wound promptly.',
        'Mga hakbang sa first aid para sa hiwa sa wrist:\n1. Kung walang nakabaong bagay, diinan ang sugat gamit ang malinis na gauze o tela. Kung tumagos ang dugo, dagdagan ng dressing nang hindi inaalis ang una.\n2. Kapag tumigil ang dugo, banlawan ang maliit at mababaw na sugat gamit ang malinis na dumadaloy na tubig.\n3. Takpan ng sterile dressing.\n4. Magpatingin agad sa campus clinic.',
      );
      final warning = tr(
        'Call emergency services immediately if bleeding is heavy or will not stop, the cut is deep, or you lose feeling or movement. Do not remove an embedded object; press around it instead.',
        'Tumawag agad sa emergency services kung malakas o hindi tumitigil ang pagdurugo, malalim ang hiwa, o nawalan ng pakiramdam o galaw. Huwag alisin ang nakabaong bagay; diinan ang paligid nito.',
      );
      final safety = thirdPerson
          ? tr(
              'Was the cut accidental, and is ${patient == 'female' ? 'she' : 'he'} safe right now?',
              'Aksidente ba ang hiwa, at ligtas ba siya ngayon?',
            )
          : tr(
              'Was the cut accidental, and are you safe right now?',
              'Aksidente ba ang hiwa, at ligtas ka ba ngayon?',
            );
      if (contextualFollowup || priorWrist) {
        return LocalAnswer(
          [steps, warning, safety].join('\n\n'),
          clinic: true,
          immediate: true,
        );
      }
      final opening = medicalOpening();
      return LocalAnswer(
        [
          if (opening.isNotEmpty) opening,
          tr(
            'If $possessive wrist is bleeding and nothing is embedded in the wound, press firmly with clean gauze or cloth. Get medical assessment promptly. AidWise has no dedicated wrist-cut guide.',
            'Kung dumudugo ang wrist ${thirdPerson ? 'niya' : 'mo'} at walang nakabaong bagay, diinan gamit ang malinis na gauze o tela. Magpatingin agad. Walang hiwalay na wrist-cut guide sa AidWise.',
          ),
          warning,
          safety,
        ].join('\n\n'),
        clinic: true,
        immediate: true,
      );
    }
    if (parts.length > 1 &&
        !(simpler && previous.isEmpty && initialGuideId != null)) {
      return LocalAnswer(
        tr(
          'You mentioned more than one body area. Which one should we look at first? If several areas are hurt, seek medical help.',
          'Maraming bahagi ng katawan ang nabanggit mo. Alin ang uunahin natin? Kung maraming parte ang nasaktan, humingi ng tulong medikal.',
        ),
        clinic: true,
      );
    }
    final matches = _matches(currentText, parts, types);
    Injury? guide = matches.length == 1 ? matches.first : null;
    if (contextualFollowup &&
        explicitParts.isEmpty &&
        explicitTypes.isEmpty &&
        rememberedGuide != null) {
      guide = rememberedGuide;
    }
    if (simpler && previous.isEmpty && initialGuideId != null) {
      guide = repository.injury(initialGuideId);
    } else if (guide == null &&
        contextualFollowup &&
        previous.isEmpty &&
        initialGuideId != null) {
      guide = repository.injury(initialGuideId);
    }
    if (guide == null && matches.length > 1) {
      final names = matches
          .map((g) => '• ${repository.displayName(g, filipino)}')
          .join('\n');
      return LocalAnswer(
        '${tr('Which of these AidWise guides is relevant?', 'Alin sa mga gabay ng AidWise ang tinutukoy mo?')}\n$names\n${tr('I cannot diagnose an injury from chat.', 'Hindi ako makapag-diagnose sa chat.')}',
      );
    }
    if (guide == null && types.isNotEmpty && parts.isEmpty) {
      final available = repository.allInjuries
          .where((g) => _typesFor(g).any(types.contains))
          .toList();
      final names = available
          .map((g) => repository.displayName(g, filipino))
          .toSet()
          .map((s) => '• $s')
          .join('\n');
      final definition =
          isDefinition && types.length == 1 && types.contains('sprain')
          ? tr(
              'A sprain is a stretch or tear of a ligament supporting a joint.\n\n',
              'Ang sprain o pilay ay pag-unat o pagkapunit ng ligament na sumusuporta sa kasukasuan.\n\n',
            )
          : '';
      return LocalAnswer(
        '$definition${varied('body_part')}${names.isEmpty ? '' : "\n\n${tr('Available related guides:', 'Mga kaugnay na gabay:')}\n$names"}',
      );
    }
    if (guide == null &&
        parts.isNotEmpty &&
        types.isEmpty &&
        (concern || contextualFollowup || awaitingType)) {
      final name = parts.map((p) => _area(p, currentText, filipino)).join(', ');
      final available = repository.allInjuries
          .where(
            (g) =>
                parts.contains(_partFor(g)) && _specificMatch(g, currentText),
          )
          .map((g) => '• ${repository.displayName(g, filipino)}')
          .join('\n');
      final opening = medicalOpening();
      return LocalAnswer(
        '${opening.isEmpty ? '' : '$opening\n\n'}${tr('What happened to $possessive $name? Tell me what you notice.', thirdPerson ? 'Ano ang nangyari sa $name niya? Ano ang napansin mo?' : 'Ano ang nangyari sa $name mo? Ano ang napansin mo?')}\n\n${tr('Available guides:', 'Mga available na gabay:')}\n$available',
      );
    }
    if (guide == null && (concern || contextualFollowup && parts.isNotEmpty)) {
      if (parts.isNotEmpty && types.isNotEmpty) {
        final area = parts
            .map((p) => _area(p, currentText, filipino))
            .join(', ');
        final kind = types.join(', ');
        final opening = medicalOpening();
        return LocalAnswer(
          '${opening.isEmpty ? '' : '$opening\n\n'}${tr('AidWise has no dedicated guide for $kind in the $area.', 'Walang hiwalay na gabay sa AidWise para sa $kind sa $area.')}\n\n${varied('no_match')}',
          clinic: true,
        );
      }
      if (any(text, [
        'fell',
        'fall',
        'slipped',
        'tripped',
        'nadulas',
        'nahulog',
        'natisod',
        'natumba',
      ])) {
        return LocalAnswer(
          [
            if (medicalOpening().isNotEmpty) medicalOpening(),
            varied('fall'),
          ].join('\n\n'),
        );
      }
      return LocalAnswer(
        [
          if (medicalOpening().isNotEmpty) medicalOpening(),
          varied('general_injury'),
        ].join('\n\n'),
        clinic: true,
      );
    }
    if (guide == null && contextualFollowup) {
      return LocalAnswer(varied('general_injury'), clinic: true);
    }
    if (guide == null) {
      return LocalAnswer(
        choose(
          filipino
              ? AssistantLanguage.filipinoUnknown
              : AssistantLanguage.unknown,
        ),
      );
    }
    if (guide.id == 'shoulders-and-arms--arm-burns-thermal-chemical-or-sun' &&
        !isDefinition &&
        !any(text, [
          'symptoms',
          'signs',
          'causes',
          'why',
          'sintomas',
          'sanhi',
          'bakit',
        ])) {
      final burnContext = '$rememberedText $text';
      final dangerous = any(burnContext, [
        'chemical',
        'acid',
        'electric',
        'electrical',
        'electricity',
        'deep burn',
        'large burn',
        'charred',
        'blackened',
        'white skin',
        'kemikal',
        'kuryente',
        'malalim na paso',
        'malaking paso',
      ]);
      if (dangerous) {
        final chemical = any(burnContext, ['chemical', 'acid', 'kemikal']);
        final electrical = any(burnContext, [
          'electric',
          'electrical',
          'electricity',
          'kuryente',
        ]);
        final extra = electrical
            ? tr(
                'Do not touch the person or electrical source until the power is safely disconnected.',
                'Huwag hawakan ang tao o pinagmumulan ng kuryente hangga’t hindi ligtas na napapatay ang kuryente.',
              )
            : chemical
            ? tr(
                'Avoid direct contact with the chemical. If safe, remove contaminated clothing and brush off dry chemical before rinsing the affected skin with plenty of cool or lukewarm running water. Follow emergency instructions; do not apply other chemicals or creams.',
                'Iwasang direktang mahawakan ang kemikal. Kung ligtas, alisin ang kontaminadong damit at alisin muna ang tuyong kemikal bago banlawan ang balat ng maraming dumadaloy na malamig-lamig na tubig. Sundin ang emergency instructions; huwag lagyan ng ibang kemikal o cream.',
              )
            : tr(
                'Follow the emergency dispatcher’s instructions. Do not apply ice or creams.',
                'Sundin ang emergency dispatcher. Huwag lagyan ng yelo o cream.',
              );
        return LocalAnswer(
          '${tr('This may be a serious burn. Get emergency medical help now.', 'Posibleng malubha ang paso. Humingi agad ng emergency medical help.')}\n\n$extra',
          guideId: guide.id,
          clinic: true,
          immediate: true,
        );
      }
      final opening = medicalOpening();
      final intro = contextualFollowup && !concern
          ? ''
          : [
              if (opening.isNotEmpty) opening,
              tr(
                'Here is how to care for a recent heat burn.',
                'Narito ang gagawin para sa bagong paso mula sa init.',
              ),
            ].join('\n\n');
      final durationQuestion = AssistantLanguage.hasRule(text, 'detail');
      final steps = tr(
        'First-aid steps:\nFor a recent heat burn:\n1. Move away from the heat source.\n2. Cool the affected skin under cool running water for 20 minutes.\n3. Remove nearby jewellery or loose clothing. Leave anything stuck to the skin in place.\n4. After cooling, cover loosely with a clean, non-stick dressing.',
        'Mga hakbang sa first aid:\nPara sa bagong paso mula sa init:\n1. Lumayo sa pinagmulan ng init.\n2. Palamigin ang apektadong balat sa dumadaloy na malamig-lamig na tubig sa loob ng 20 minuto.\n3. Alisin ang alahas o maluwag na damit malapit sa paso. Huwag alisin ang nakadikit sa balat.\n4. Pagkatapos palamigin, takpan nang maluwag gamit ang malinis na non-stick dressing.',
      );
      final avoid = tr(
        'What to avoid:\n• Do not use ice, toothpaste, butter, oils or creams on a fresh burn.\n• Do not burst blisters.',
        'Mga dapat iwasan:\n• Huwag gumamit ng yelo, toothpaste, butter, langis o cream sa bagong paso.\n• Huwag putukin ang paltos.',
      );
      final help = tr(
        'When to get help:\nVisit the campus clinic promptly for assessment. Seek emergency medical help for a deep, large, chemical or electrical burn. What caused the burn: heat, a chemical or electricity?',
        'Kailan humingi ng tulong:\nMagpatingin agad sa campus clinic. Humingi ng emergency medical help kung malalim, malaki, kemikal o kuryente ang sanhi ng paso. Ano ang sanhi: init, kemikal o kuryente?',
      );
      return LocalAnswer(
        [
          if (intro.isNotEmpty) intro,
          if (durationQuestion)
            tr(
              'For a recent heat burn, cool the skin under running cool water for 20 minutes. Healing time depends on the depth and size of the burn; the clinic should assess it.',
              'Kung bagong paso mula sa init, palamigin sa dumadaloy na malamig-lamig na tubig sa loob ng 20 minuto. Depende sa lalim at laki ng paso ang paggaling; magpatingin sa clinic.',
            )
          else if (!any(text, ['avoid', 'bawal', 'huwag']))
            steps,
          avoid,
          help,
        ].join('\n\n'),
        guideId: guide.id,
        clinic: true,
        immediate: true,
      );
    }
    if (guide.isUrgent && !has(normalize(guide.name), 'nosebleed')) {
      final opening = medicalOpening();
      return LocalAnswer(
        [
          if (opening.isNotEmpty) opening,
          tr(
            'This injury may be serious. Please seek medical assessment promptly rather than relying on chat.',
            'Posibleng malala ang pinsala. Magpatingin agad sa doktor o clinic.',
          ),
        ].join('\n\n'),
        guideId: guide.id,
        clinic: true,
        immediate: true,
      );
    }

    final translated = filipino && repository.hasFilipino(guide.id);
    final display = repository.displayGuide(guide, translated);
    String bullets(Iterable<String> items) =>
        items.where((s) => s.trim().isNotEmpty).map((s) => '• $s').join('\n');
    final sections = <String>[];
    final opening = medicalOpening();
    if (opening.isNotEmpty) sections.add(opening);
    if (simpler) {
      sections.add(
        tr(
          'Here are the steps in a more readable format.',
          'Narito ang mga hakbang sa mas madaling basahing format.',
        ),
      );
    }
    if (filipino && !translated) {
      sections.add(
        'English pa ang detalye ng gabay na ito. Hindi pa kumpleto ang salin sa Filipino.',
      );
    }
    if (isDefinition && !any(text, ['what should', 'ano ang gagawin'])) {
      sections.add(
        display.description.isEmpty ? display.summary : display.description,
      );
    } else if (any(text, ['avoid', 'do not', 'don t', 'bawal', 'huwag'])) {
      sections.add(
        '${tr('What to avoid:', 'Mga dapat iwasan:')}\n${bullets(display.avoid)}',
      );
    } else if (any(text, ['symptoms', 'signs', 'senyales', 'sintomas']) &&
        !any(text, ['warning signs'])) {
      sections.add(
        '${tr('Signs and symptoms:', 'Mga senyales at sintomas:')}\n${bullets(display.symptoms)}',
      );
    } else if (any(text, ['cause', 'causes', 'why', 'bakit', 'sanhi'])) {
      sections.add(
        '${tr('Possible causes:', 'Mga posibleng sanhi:')}\n${bullets(display.causes)}',
      );
    } else if (any(text, [
      'when to seek help',
      'when to see',
      'warning signs',
      'kailan',
      'when should',
    ])) {
      sections.add(
        '${tr('When to get help:', 'Kailan humingi ng tulong:')}\n${display.helpText}\n${bullets(display.help)}',
      );
    } else {
      final safe = display.steps
          .where(
            (s) => !any(normalize('${s.title} ${s.body}'), [
              'medication',
              'medicine',
              'painkiller',
              'paracetamol',
              'acetaminophen',
              'ibuprofen',
              'antibiotic',
              'ointment',
              'aspirin',
              'gamot',
            ]),
          )
          .toList();
      if (safe.isNotEmpty) {
        sections.add(
          '${tr('First-aid steps:', 'Mga hakbang sa first aid:')}\n${safe.asMap().entries.map((e) => '${e.key + 1}. ${e.value.title.isEmpty ? '' : '${e.value.title}: '}${simpler ? e.value.body.replaceAllMapped(RegExp(r'(?<=[.!?])\s+(?=[A-Z])'), (m) => '\n') : e.value.body}').join(simpler ? '\n\n' : '\n')}',
        );
      }
      if (safe.length != display.steps.length) {
        sections.add(
          tr(
            'Ask a healthcare professional about medication or treatment.',
            'Magtanong sa doktor tungkol sa gamot o treatment.',
          ),
        );
      }
      if (display.avoid.isNotEmpty) {
        sections.add(
          '${tr('What to avoid:', 'Mga dapat iwasan:')}\n${bullets(display.avoid)}',
        );
      }
      if (display.helpText.isNotEmpty || display.help.isNotEmpty) {
        sections.add(
          '${tr('When to get help:', 'Kailan humingi ng tulong:')}\n${display.helpText}\n${bullets(display.help)}',
        );
      }
    }
    if (any(text, ['supplies', 'kit', 'gamit'])) {
      final items = mentionedKitItems(guide, kit);
      sections.add(
        items.isEmpty
            ? tr(
                'No saved supplies match the guide.',
                'Walang napiling gamit na tumutugma sa gabay.',
              )
            : '${tr('Matching saved supplies:', 'Mga naka-save na gamit:')}\n${bullets(items.map((i) => i.label))}',
      );
    }
    sections.add(
      tr(
        'For serious, worsening or unclear symptoms, seek medical help promptly.',
        'Kung malala, lumalala o hindi malinaw ang sintomas, humingi agad ng tulong medikal.',
      ),
    );
    return LocalAnswer(sections.join('\n\n'), guideId: guide.id, clinic: true);
  }

  LocalAnswer _simplifyGuide(Injury guide, bool fil) {
    String tr(String en, String tl) => fil ? tl : en;
    final translated = fil && repository.hasFilipino(guide.id);
    final display = repository.displayGuide(guide, translated);
    if (guide.id == 'shoulders-and-arms--arm-burns-thermal-chemical-or-sun') {
      return LocalAnswer(
        tr(
          'For a recent heat burn:\n1. Move away from the heat.\n2. Cool the burn with cool running water for 20 minutes.\n3. Remove nearby loose clothing and jewellery, but leave anything stuck to the skin.\n4. Cover loosely with a clean non-stick dressing after cooling.\n\nDo not use ice, creams or toothpaste. Do not burst blisters.\n\nGet medical assessment. For deep, large, chemical or electrical burns, seek emergency help immediately. Do not touch an electrical source until it is safe.',
          'Para sa bagong paso mula sa init:\n1. Lumayo sa init.\n2. Palamigin ang paso sa dumadaloy na malamig-lamig na tubig sa loob ng 20 minuto.\n3. Alisin ang maluwag na damit at alahas sa paligid. Huwag alisin ang nakadikit sa balat.\n4. Takpan nang maluwag gamit ang malinis na non-stick dressing pagkatapos palamigin.\n\nHuwag lagyan ng yelo, cream o toothpaste. Huwag putukin ang paltos.\n\nMagpatingin. Kung malalim, malaki, kemikal o kuryente ang sanhi ng paso, humingi agad ng emergency help. Huwag hawakan ang electrical source hangga’t hindi ligtas.',
        ),
        guideId: guide.id,
        clinic: true,
        immediate: true,
      );
    }
    final sections = <String>[
      if (guide.isUrgent)
        tr(
          'This injury may need urgent medical care. For a serious or life-threatening injury, get emergency help now. Do not delay care to read this guide.',
          'Posibleng kailangan ng agarang tulong medikal. Kung malala o nanganganib ang buhay, humingi agad ng emergency help. Huwag ipagpaliban ang pagpapagamot.',
        ),
      if (fil && !translated) 'English pa ang gabay na ito.',
      tr(
        'First-aid steps, in simpler words:',
        'Mga hakbang sa first aid sa mas simpleng salita:',
      ),
    ];
    final replacements = <String, String>{
      'as soon as possible after impact': 'as soon as you can after the injury',
      'strenuous upper-body activity':
          'heavy lifting or hard upper-body exercise',
      'affected area': 'injured area',
      'elevate': 'raise',
      'Elevation': 'Raising the injured area',
      'approximately': 'about',
      'immediately': 'right away',
      'medical evaluation': 'a medical check',
      'medical assessment': 'a medical check',
      'administer': 'give',
      'utilize': 'use',
      'subsequently': 'afterward',
      'prior to': 'before',
      'refrain from': 'avoid',
      'discontinue': 'stop',
      'in the event of': 'if there is',
      'in order to': 'to',
      'seek medical attention': 'get medical help',
    };
    String plainStep(String text) {
      var result = text;
      if (!translated) {
        for (final entry in replacements.entries) {
          result = result.replaceAll(
            RegExp('\\b${RegExp.escape(entry.key)}\\b', caseSensitive: false),
            entry.value,
          );
        }
      }
      return result;
    }

    var n = 0;
    var omitted = false;
    for (final step in display.steps) {
      if (any(normalize('${step.title} ${step.body}'), [
        'medication',
        'medicine',
        'painkiller',
        'paracetamol',
        'acetaminophen',
        'ibuprofen',
        'antibiotic',
        'ointment',
        'aspirin',
        'gamot',
      ])) {
        omitted = true;
        continue;
      }
      final body = plainStep(step.body.isNotEmpty ? step.body : step.title);
      if (body.isNotEmpty) sections.add('${++n}. $body');
    }
    if (omitted) {
      sections.add(
        tr(
          'Ask a healthcare professional about medication or treatment.',
          'Magtanong sa doktor tungkol sa gamot o treatment.',
        ),
      );
    }
    if (display.avoid.isNotEmpty) {
      sections.add(
        '${tr('What to avoid:', 'Mga dapat iwasan:')}\n${display.avoid.map((v) => '• ${plainStep(v)}').join('\n')}',
      );
    }
    if (display.helpText.isNotEmpty || display.help.isNotEmpty) {
      sections.add(
        '${tr('When to get help:', 'Kailan humingi ng tulong:')}\n${plainStep(display.helpText)}\n${display.help.map((v) => '• ${plainStep(v)}').join('\n')}',
      );
    }
    sections.add(
      tr(
        'For serious, worsening or unclear symptoms, seek medical help promptly.',
        'Kung malala, lumalala o hindi malinaw ang sintomas, humingi agad ng tulong medikal.',
      ),
    );
    return LocalAnswer(
      sections.join('\n\n'),
      guideId: guide.id,
      clinic: true,
      immediate: guide.isUrgent,
    );
  }
}
