import 'dart:convert';

import 'package:flutter/services.dart';

import 'assistant_language.dart';
import 'chat_service.dart';

class EasterEggReply {
  final String text;
  final String message;
  const EasterEggReply(this.text, this.message);
}

class EasterEggService {
  static final Map<bool, Map<String, dynamic>> _data = {};
  static Future<void> load() async {
    for (final fil in [false, true]) {
      try {
        final lang = fil ? 'filipino' : 'english';
        _data[fil] = Map<String, dynamic>.from(
          jsonDecode(
            await rootBundle.loadString(
              'assets/data/nlp/$lang/easter_eggs.json',
            ),
          ) as Map,
        );
      } catch (_) {
        _data.remove(fil);
      }
    }
  }

  static EasterEggReply? match(
    String raw,
    bool fil,
    List<ChatMessage> history,
  ) {
    final data = _data[fil];
    if (data == null || data['enabled'] != true) return null;
    final question = AssistantLanguage.plain(raw);
    final m = RegExp(
      r'^(?:(?:hi|hey|hello|please|mr p wise|aidwise|well|um) )*(?:(?:do you know|can you tell me|could you tell me|i want to know|i wonder|do you remember|alam mo ba|kilala mo ba|pakisabi|paki explain) )?(?:who (?:is|was)|who s|whos|sino (?:si|ang)|tell me about|do you know|do you remember|kilala mo ba|alam mo ba kung sino si|alam mo ba kung sino ang|tell me who is) (.+)$',
    ).firstMatch(question);
    final direct = RegExp(
      r'^(?:do you know|do you remember|kilala mo ba(?: si| ang)?|alam mo ba|tell me about|have you heard of) (.+)$',
    ).firstMatch(question);
    final reverse = RegExp(
      r'^(.+) (?:who is she|who is that|who is it|sino siya|sino ba siya|kilala mo ba siya|do you know her)$',
    ).firstMatch(question);
    final identity = m ?? direct ?? reverse;
    final name = identity
        ?.group(1)
        ?.replaceFirst(
          RegExp(
            r'^(?:who (?:is|was)|who s|who|sino (?:si|ang)|kung sino si|kung sino ang|si|ang) ',
          ),
          '',
        )
        .replaceFirst(
          RegExp(
            r' (?:please|po|ba|nga|really|by the way|in this app|in aidwise|is|was|siya|ito|naman|actually)$',
          ),
          '',
        )
        .trim();
    final names = List<String>.from(data['names'] as List? ?? []);
    final exact =
        name != null &&
        names.any((n) {
          final expected = AssistantLanguage.plain(n);
          return expected == name ||
              expected.length >= 5 &&
                  name.length >= 4 &&
                  AssistantLanguage.oneEdit(expected, name);
        });
    final identityCue = RegExp(
      r'\b(?:who|sino|whos|who s|tell me about|know|remember|heard of|kilala|alam mo)\b',
    ).hasMatch(question);
    final flexible =
        identityCue &&
        names.any((n) {
          final expected = AssistantLanguage.plain(n);
          if (expected == 'may') {
            return RegExp(
              r'\b(?:who (?:is|was)|who s|whos|sino (?:si|ang)|kilala mo ba si|know who) may(?: is| was| po| ba)?$',
            ).hasMatch(question);
          }
          return ' $question '.contains(' $expected ');
        });
    if (!exact && !flexible) return null;
    final replies = List<String>.from(data['responses'] as List? ?? []);
    if (replies.isEmpty || data['message'] is! String) return null;
    return EasterEggReply(
      AssistantLanguage.choose(replies, history),
      data['message'] as String,
    );
  }
}
