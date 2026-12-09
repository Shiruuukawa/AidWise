class GuideStep {
  final String title;
  final String body;
  const GuideStep({required this.title, required this.body});
  factory GuideStep.fromJson(Map<String, dynamic> j) => GuideStep(
    title: (j['title'] ?? '') as String,
    body: (j['body'] ?? '') as String,
  );
}

class Source {
  final String label;
  final String url;
  const Source({required this.label, required this.url});
  factory Source.fromJson(Map<String, dynamic> j) => Source(
    label: (j['label'] ?? '') as String,
    url: (j['url'] ?? '') as String,
  );
}

class Injury {
  final String id;
  final String name;
  final String summary;
  final String description;
  final List<String> symptoms;
  final List<String> causes;
  final List<GuideStep> steps;
  final List<String> avoid;
  final String helpText;
  final List<String> help;
  final List<Source> sources;
  late final String bodyPartName;

  Injury({
    required this.id,
    required this.name,
    required this.summary,
    required this.description,
    required this.symptoms,
    required this.causes,
    required this.steps,
    required this.avoid,
    required this.helpText,
    required this.help,
    required this.sources,
  });

  factory Injury.fromJson(Map<String, dynamic> j) => Injury(
    id: j['id'] as String,
    name: j['name'] as String,
    summary: (j['summary'] ?? '') as String,
    description: (j['description'] ?? '') as String,
    symptoms: List<String>.from(j['symptoms'] ?? const []),
    causes: List<String>.from(j['causes'] ?? const []),
    steps: ((j['steps'] ?? const []) as List)
        .map((e) => GuideStep.fromJson(e as Map<String, dynamic>))
        .toList(),
    avoid: List<String>.from(j['avoid'] ?? const []),
    helpText: (j['help_text'] ?? '') as String,
    help: List<String>.from(j['help'] ?? const []),
    sources: ((j['sources'] ?? const []) as List)
        .map((e) => Source.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  String get _lower => name.toLowerCase();

  bool get isUrgent {
    const k = [
      'suspected',
      'fracture',
      'dislocation',
      'trauma',
      'chemical',
      'bleeding',
      'choking',
      'swallowing',
      'concussion',
    ];
    return k.any(_lower.contains);
  }

  bool get showInfectionNote {
    const k = [
      'cut',
      'scrape',
      'scratch',
      'abrasion',
      'burn',
      'blister',
      'laceration',
      'torn',
    ];
    return k.any(_lower.contains);
  }
}

class BodyPart {
  final String id;
  final String name;
  final List<Injury> injuries;
  BodyPart({required this.id, required this.name, required this.injuries}) {
    for (final i in injuries) {
      i.bodyPartName = name;
    }
  }
  factory BodyPart.fromJson(Map<String, dynamic> j) => BodyPart(
    id: j['id'] as String,
    name: j['name'] as String,
    injuries: ((j['injuries'] ?? const []) as List)
        .map((e) => Injury.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}
