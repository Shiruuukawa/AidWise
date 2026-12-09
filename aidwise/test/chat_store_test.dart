import 'dart:convert';

import 'package:aid_wise/data/chat_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('chat expiry and creation time', () {
    final now = DateTime(2026, 12, 9, 10);
    expect(ChatStore.shouldStartNewChat(null, now), isFalse);
    expect(
      ChatStore.shouldStartNewChat(
        now.subtract(const Duration(seconds: 59)),
        now,
      ),
      isFalse,
    );
    expect(
      ChatStore.shouldStartNewChat(
        now.subtract(const Duration(seconds: 60)),
        now,
      ),
      isTrue,
    );
    final thread = ChatThread(
      'id',
      now,
      [],
      created: now.subtract(const Duration(minutes: 2)),
    );
    expect(ChatThread.fromJson(thread.toJson()).created, thread.created);
  });
  test(
    'cold launch starts a blank chat while preserving saved history',
    () async {
      SharedPreferences.setMockInitialValues({
        'ai_chat_history_v1': jsonEncode([
          ChatThread('old', DateTime(2026, 12, 8), [
            const ChatMessage('Previous question', fromUser: true),
          ]).toJson(),
        ]),
      });
      final store = ChatStore.instance;
      await store.init();
      expect(store.activeId, isNull);
      expect(store.messages, isEmpty);
      expect(store.threads.single.id, 'old');
      await store.add(const ChatMessage('New question', fromUser: true));
      final current = store.activeId;
      expect(current, isNot('old'));
      expect(store.threads.length, 2);
      await store.init();
      expect(store.activeId, current);
      store.select('old');
      expect(store.messages.single.text, 'Previous question');
      await store.clear();
      expect(store.threads, isEmpty);
      expect(store.activeId, isNull);
      expect(store.messages, isEmpty);
    },
  );
}
