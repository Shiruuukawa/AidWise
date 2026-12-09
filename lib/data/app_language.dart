import 'package:material_ui/material_ui.dart';

import 'app_state.dart';

class AppLanguageScope extends InheritedNotifier<AppState> {
  const AppLanguageScope({
    super.key,
    required super.child,
    required AppState notifier,
  }) : super(notifier: notifier);
}

const _labels = <String, String>{
  "Click here to ask Mr. P. Wise.":
      "Pindutin dito para magtanong kay Mr. P. Wise.",
  "Filipino translates app guidance. The chatbot has its own ENG/FIL setting. Some medical guides remain in English.": "Isinasalin sa Filipino ang gabay sa app. May sariling ENG/FIL setting ang chatbot. English pa ang ilang medical guides.",
  "Home": "Home",
  "Guide": "Gabay",
  "Emergency": "Emergency",
  "Settings": "Settings",
  "How are you feeling today?": "Kumusta ang pakiramdam mo ngayon?",
  "Your campus first aid companion.": "Kasama mo sa first aid sa campus.",
  "Search injuries or symptoms": "Maghanap ng pinsala o sintomas",
  "AIDWISE ASSISTANT": "AIDWISE ASSISTANT",
  "Not sure what to do?": "Hindi alam ang gagawin?",
  "Describe your injury and find relevant first aid information.":
      "Ilarawan ang pinsala at maghanap ng kaugnay na first aid.",
  "Ask AidWise": "Magtanong sa AidWise",
  "Explore by body part": "Maghanap ayon sa bahagi ng katawan",
  "First aid guide": "Gabay sa first aid",
  "Campus clinic": "Clinic sa campus",
  "First aid kit": "First aid kit",
  "Saved guides": "Mga naka-save na gabay",
  "Common injuries": "Karaniwang pinsala",
  "Safety first": "Unahin ang kaligtasan",
  "Serious injury? Contact emergency services. Don't wait for an AI response.": "Malala ang pinsala? Tumawag sa emergency services. Huwag hintayin ang sagot ng AI.",
  "Minor cuts": "Maliliit na hiwa",
  "Sprains": "Pilay",
  "Nosebleeds": "Dugo sa ilong",
  "Scrapes": "Gasgas",
  "Bruises": "Pasa",
  "Minor burns": "Banayad na paso",
  "Blisters": "Paltos",
  "Swelling": "Pamamaga",
  "Eye irritation": "Iritasyon sa mata",
  "Check for updates": "Tingnan kung may update",
  "Check the latest GitHub release": "Tingnan ang pinakabagong GitHub release",
  "Where does it hurt?": "Saan masakit?",
  "Choose the affected area to find a guide.":
      "Piliin ang apektadong bahagi upang makahanap ng gabay.",
  "Not sure? Choose the closest affected area.":
      "Hindi sigurado? Piliin ang pinakamalapit na apektadong bahagi.",
  "Step 1 of 3 · Body part": "Hakbang 1 sa 3 · Bahagi ng katawan",
  "Body parts": "Mga bahagi ng katawan",
  "Step 2 of 3 · Injury": "Hakbang 2 sa 3 · Pinsala",
  "Step 3 of 3 · First aid": "Hakbang 3 sa 3 · First aid",
  "What happened? Choose the closest match.":
      "Ano ang nangyari? Piliin ang pinakamalapit na tugma.",
  "Unsure which injury to choose?":
      "Hindi sigurado kung aling pinsala ang pipiliin?",
  "AI can suggest a guide from your description. It cannot diagnose an injury.": "Makatutulong ang AI sa paghahanap ng gabay mula sa paglalarawan mo. Hindi ito nagdi-diagnose.",
  "Get an AI guide suggestion": "Humingi ng mungkahing gabay sa AI",
  "Don't delay urgent care": "Huwag ipagpaliban ang agarang tulong",
  "Severe pain, heavy bleeding or a visibly deformed limb? Seek urgent medical help.": "Matinding sakit, malakas na pagdurugo o deformity ng braso o binti? Humingi agad ng tulong medikal.",
  "Need to contact?": "Kailangan ng contact?",
  "School Clinic": "School clinic",
  "Clinic personnel": "Mga tauhan ng clinic",
  "Call School Clinic": "Tawagan ang school clinic",
  "Nearby Medical Facilities": "Mga malapit na pagamutan",
  "Off-campus care when you need more help.":
      "Tulong medikal sa labas ng campus.",
  "Call Health Office": "Tawagan ang health office",
  "Call Hospital": "Tawagan ang ospital",
  "View in Map >": "Tingnan sa mapa >",
  "Open 24 Hours": "Bukas nang 24 oras",
  "While you get help": "Habang humihingi ng tulong",
  "Close map": "Isara ang mapa",
  "Pinch to zoom • Drag to move": "Kurutin para mag-zoom • I-drag para gumalaw",
  "First-aid steps": "Mga hakbang sa first aid",
  "View first-aid steps": "Tingnan ang mga hakbang sa first aid",
  "Need a simpler explanation?": "Kailangan ng mas simpleng paliwanag?",
  "Sources": "Mga sanggunian",
  "Source": "Sanggunian",
  "Quick access to your bookmarked first-aid guides.":
      "Madaling buksan ang iyong naka-save na first-aid guides.",
  "Search saved guides": "Maghanap sa naka-save na gabay",
  "Search": "Maghanap",
  "Try “nosebleed”, “sprain”, “burn” or a body part.":
      "Subukan ang “nosebleed”, “pilay”, “paso” o bahagi ng katawan.",
  "Basic items worth keeping ready. Tick what you already have.":
      "Mga pangunahing gamit na dapat handa. Markahan ang mayroon ka.",
  "Your selections are remembered on this device and used to highlight supplies mentioned in first-aid guides. They are also ready for future AI suggestions.": "Naka-save sa device ang mga napili mo. Ginagamit ang mga ito sa first-aid guides at sa AI suggestions.",
  "Keep it ready": "Panatilihing handa",
  "Check expiry dates regularly and restock items after you use them.":
      "Regular na tingnan ang expiry dates at palitan ang mga nagamit.",
  "Language": "Wika",
  "Appearance": "Itsura",
  "Automatic follows your device appearance.":
      "Susunod ang Automatic sa itsura ng iyong device.",
  "Automatic (device)": "Automatic (device)",
  "Light theme": "Light theme",
  "Dark theme": "Dark theme",
  "Make AidWise work for you.": "Iayon ang AidWise sa iyong gusto.",
  "PREFERENCES": "MGA PREFERENCES",
  "INFORMATION & PRIVACY": "IMPORMASYON AT PRIVACY",
  "DEVELOPMENT": "DEVELOPMENT",
  "Clear Data": "Burahin ang data",
  "Delete saved guides, kit selections & AI chats":
      "Burahin ang naka-save na gabay, kit selections at AI chats",
  "Privacy information": "Impormasyon sa privacy",
  "Understand how your information is used":
      "Alamin kung paano ginagamit ang iyong impormasyon",
  "About AidWise": "Tungkol sa AidWise",
  "Purpose, sources and limitations": "Layunin, mga sanggunian at limitasyon",
  "Official Website": "Official Website",
  "Visit the AidWise website": "Bisitahin ang website ng AidWise",
  "Source Code": "Source Code",
  "View the project on GitHub": "Tingnan ang proyekto sa GitHub",
  "About": "Tungkol sa app",
  "Know what to do. Be ready to help.":
      "Alamin ang gagawin. Maging handang tumulong.",
  "First aid for student life": "First aid para sa estudyante",
  "AI supports. It doesn’t diagnose.":
      "Tumutulong ang AI. Hindi ito nagdi-diagnose.",
  "AI suggestions help you find or understand a guide. They can be inaccurate and must never replace professional advice.": "Tumutulong ang AI suggestions sa paghahanap at pag-unawa sa gabay. Maaari itong magkamali at hindi kapalit ng propesyonal na payo.",
  "Medical disclaimer": "Paalalang medikal",
  "How your information is used": "Paano ginagamit ang impormasyon mo",
  "Your choice": "Iyong pagpili",
  "You can delete your saved guides, kit selections and AI chat history on this device whenever you want.": "Maaari mong burahin ang saved guides, kit selections at AI chat history sa device anumang oras.",
  "Newest first": "Pinakabago muna",
  "Oldest first": "Pinakaluma muna",
  "A–Z": "A–Z",
  "Head": "Ulo",
  "Face": "Mukha",
  "Eyes": "Mata",
  "Ears": "Tainga",
  "Nose": "Ilong",
  "Mouth and teeth": "Bibig at ngipin",
  "Neck": "Leeg",
  "Shoulders and arms": "Balikat at braso",
  "Chest": "Dibdib",
  "Stomach": "Tiyan",
  "Back": "Likod",
  "Hands and fingers": "Kamay at daliri",
  "Wrists": "Wrist",
  "Legs": "Binti",
  "Ankles": "Ankle",
  "Feet and toes": "Paa at daliri sa paa",
};

String appLabel(BuildContext context, String english) {
  context.dependOnInheritedWidgetOfExactType<AppLanguageScope>();
  return AppState.instance.filipino ? _labels[english] ?? english : english;
}
