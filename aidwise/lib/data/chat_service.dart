import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatMessage {
  final String text;
  final bool fromUser;
  final String? reference;
  final int? referenceIndex;
  final bool? referenceFromUser;
  final String? guideId;
  final bool clinic;
  final List<String> links;
  const ChatMessage(
    this.text, {
    required this.fromUser,
    this.reference,
    this.referenceIndex,
    this.referenceFromUser,
    this.guideId,
    this.clinic = false,
    this.links = const [],
  });
  Map<String, dynamic> toJson() => {
    'text': text,
    'fromUser': fromUser,
    'reference': reference,
    'referenceIndex': referenceIndex,
    'referenceFromUser': referenceFromUser,
    'guideId': guideId,
    'clinic': clinic,
    'links': links,
  };
  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    j['text'] as String,
    fromUser: j['fromUser'] == true,
    reference: j['reference'] as String?,
    referenceIndex: j['referenceIndex'] as int?,
    referenceFromUser: j['referenceFromUser'] as bool?,
    guideId: j['guideId'] as String?,
    clinic: j['clinic'] == true,
    links: (j['links'] as List? ?? const []).whereType<String>().toList(),
  );
}

class ChatThread {
  final String id;
  DateTime updated;
  final DateTime created;
  final List<ChatMessage> messages;
  ChatThread(this.id, this.updated, this.messages, {DateTime? created})
    : created = created ?? updated;
  String get title {
    final text = messages
        .firstWhere(
          (m) => m.fromUser,
          orElse: () => const ChatMessage('New Chat', fromUser: true),
        )
        .text;
    return text.length > 52 ? '${text.substring(0, 52)}…' : text;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'updated': updated.toIso8601String(),
    'created': created.toIso8601String(),
    'messages': messages.map((m) => m.toJson()).toList(),
  };
  factory ChatThread.fromJson(Map<String, dynamic> j) => ChatThread(
    j['id'] as String,
    DateTime.parse(j['updated'] as String),
    (j['messages'] as List)
        .map((m) => ChatMessage.fromJson(Map<String, dynamic>.from(m as Map)))
        .toList(),
    created:
        DateTime.tryParse(j['created'] as String? ?? '') ??
        DateTime.fromMicrosecondsSinceEpoch(
          int.tryParse(j['id'] as String) ??
              DateTime.parse(j['updated'] as String).microsecondsSinceEpoch,
        ),
  );
}

class ChatStore extends ChangeNotifier {
  ChatStore._();
  static final instance = ChatStore._();
  static const _key = 'ai_chat_history_v1';
  final List<ChatThread> _threads = [];
  ChatThread? _active;
  Future<void>? _load;
  Future<void> _writes = Future.value();
  SharedPreferences? _prefs;
  int generation = 0;
  List<ChatMessage> get messages => _active?.messages ?? const [];
  List<ChatThread> get threads => List.unmodifiable(
    List<ChatThread>.of(_threads)
      ..sort((a, b) => b.created.compareTo(a.created)),
  );
  String? get activeId => _active?.id;

  static bool shouldStartNewChat(DateTime? left, DateTime now) =>
      left != null && now.difference(left) >= const Duration(minutes: 1);

  Future<void> init() => _load ??= _read();
  Future<void> _read() async {
    _prefs = await SharedPreferences.getInstance();
    try {
      final data = jsonDecode(_prefs!.getString(_key) ?? '[]') as List;
      _threads.addAll(
        data.map(
          (j) => ChatThread.fromJson(Map<String, dynamic>.from(j as Map)),
        ),
      );
      _active = null;
    } catch (_) {
      _threads.clear();
      _active = null;
    }
    notifyListeners();
  }

  Future<void> _save() {
    final snapshot = jsonEncode(_threads.map((t) => t.toJson()).toList());
    _writes = _writes.catchError((Object _) {}).then((_) async {
      await _prefs?.setString(_key, snapshot);
    });
    return _writes;
  }

  Future<void> add(ChatMessage message) async {
    if (_active == null) {
      final now = DateTime.now();
      _active = ChatThread(now.microsecondsSinceEpoch.toString(), now, []);
      _threads.add(_active!);
      if (_threads.length > 50) _threads.removeAt(0);
    }
    _active!.messages.add(message);
    _active!.updated = DateTime.now();
    notifyListeners();
    await _save();
  }

  void newChat() {
    generation++;
    _active = null;
    notifyListeners();
  }

  void select(String id) {
    generation++;
    _active = null;
    for (final thread in _threads) {
      if (thread.id == id) {
        _active = thread;
        break;
      }
    }
    notifyListeners();
  }

  Future<void> delete(String id) async {
    if (_active?.id == id) newChat();
    _threads.removeWhere((t) => t.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> clear() async {
    generation++;
    await init();
    _active = null;
    _threads.clear();
    notifyListeners();
    _writes = _writes.catchError((Object _) {}).then((_) async {
      await _prefs?.remove(_key);
    });
    await _writes;
  }
}
