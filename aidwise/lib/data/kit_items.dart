import 'models.dart';

class KitItem {
  final String id;
  final String label;
  final String pattern;
  const KitItem(this.id, this.label, this.pattern);
}

const kitItems = <KitItem>[
  KitItem(
    'adhesive_bandages',
    'Adhesive bandages (assorted sizes)',
    r'\b(adhesive bandages?|plasters?)\b',
  ),
  KitItem('gauze', 'Sterile gauze pads', r'\bgauze\b'),
  KitItem('tape', 'Medical tape', r'\bmedical tape\b'),
  KitItem(
    'elastic_bandage',
    'Elastic (compression) bandage',
    r'\b(elastic|compression) bandages?\b',
  ),
  KitItem(
    'sling',
    'Triangular bandage or sling',
    r'\b(triangular bandages?|slings?)\b',
  ),
  KitItem('antiseptic_wipes', 'Antiseptic wipes', r'\bantiseptic wipes?\b'),
  KitItem(
    'antibiotic_ointment',
    'Antibiotic ointment',
    r'\bantibiotic ointment\b',
  ),
  KitItem('gloves', 'Disposable gloves', r'\b(disposable )?gloves\b'),
  KitItem('scissors', 'Scissors', r'\bscissors\b'),
  KitItem('tweezers', 'Tweezers', r'\btweezers\b'),
  KitItem('cold_pack', 'Instant cold pack', r'\bcold packs?\b'),
  KitItem('saline', 'Sterile saline (for rinsing)', r'\b(sterile )?saline\b'),
  KitItem('thermometer', 'Thermometer', r'\bthermometers?\b'),
  KitItem('contacts', 'Emergency contact list', r'\bemergency contact list\b'),
];

List<String> selectedKitLabels(Set<String> selected) => [
  for (final item in kitItems)
    if (selected.contains(item.id)) item.label,
];

List<KitItem> mentionedKitItems(Injury injury, Set<String> selected) {
  final instructions = injury.steps
      .map((step) => '${step.title} ${step.body}')
      .join('\n')
      .replaceAll(RegExp(r'\bblister plasters?\b', caseSensitive: false), '');
  return [
    for (final item in kitItems)
      if (selected.contains(item.id) &&
          RegExp(item.pattern, caseSensitive: false).hasMatch(instructions))
        item,
  ];
}
