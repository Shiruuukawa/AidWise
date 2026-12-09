import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

class GuideRepository {
  GuideRepository._();
  static final GuideRepository instance = GuideRepository._();

  List<BodyPart> bodyParts = const [];
  final Map<String, Injury> _byId = {};
  Map<String, dynamic> _fil = {};
  Map<String, String> _filTitles = {};
  String displayName(Injury guide, bool filipino) =>
      filipino ? _filTitles[guide.id] ?? guide.name : guide.name;
  bool hasFilipino(String id) => _fil[id] is Map;

  Injury displayGuide(Injury original, bool filipino) {
    if (!filipino || !hasFilipino(original.id)) return original;
    final j = _fil[original.id] as Map<String, dynamic>;
    return Injury(
      id: original.id,
      name: original.name,
      summary: j['summary'] as String,
      description: j['description'] as String,
      symptoms: List<String>.from(j['symptoms']),
      causes: List<String>.from(j['causes']),
      steps: (j['steps'] as List)
          .map((s) => GuideStep.fromJson(s as Map<String, dynamic>))
          .toList(),
      avoid: List<String>.from(j['avoid']),
      helpText: j['help_text'] as String,
      help: List<String>.from(j['help']),
      sources: original.sources,
    )..bodyPartName = original.bodyPartName;
  }

  bool get loaded => bodyParts.isNotEmpty;

  Future<void> load() async {
    if (loaded) return;
    final raw = await rootBundle.loadString('assets/data/guides.json');
    parse(raw);
    try {
      _fil = jsonDecode(
        await rootBundle.loadString('assets/data/guides_fil.json'),
      ) as Map<String, dynamic>;
    } catch (_) {
      _fil = {};
    }
    try {
      _filTitles = Map<String, String>.from(
        jsonDecode(
          await rootBundle.loadString('assets/data/guide_titles_fil.json'),
        ) as Map,
      );
    } catch (_) {
      _filTitles = {};
    }
  }

  void parse(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    bodyParts = (map['bodyParts'] as List)
        .map((e) => BodyPart.fromJson(e as Map<String, dynamic>))
        .toList();
    _byId
      ..clear()
      ..addEntries(
        bodyParts.expand((b) => b.injuries).map((i) => MapEntry(i.id, i)),
      );
  }

  Injury? injury(String id) => _byId[id];
  Iterable<Injury> get allInjuries => _byId.values;

  List<Injury> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final hits = <Injury>[];
    for (final i in allInjuries) {
      final inName =
          i.name.toLowerCase().contains(q) ||
          i.bodyPartName.toLowerCase().contains(q);
      final inText =
          i.description.toLowerCase().contains(q) ||
          i.symptoms.any((s) => s.toLowerCase().contains(q));
      if (inName) {
        hits.insert(0, i);
      } else if (inText) {
        hits.add(i);
      }
    }
    return hits;
  }
}
