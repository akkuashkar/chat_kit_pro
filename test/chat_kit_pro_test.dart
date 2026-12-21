import 'package:chat_kit_pro/chat_kit_pro.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChatUser', () {
    test('initials from full name', () {
      const user = ChatUser(id: '1', name: 'Muhammed Ashkar');
      expect(user.initials, 'MA');
    });

    test('initials from single name', () {
      const user = ChatUser(id: '1', name: 'Sara');
      expect(user.initials, 'S');
    });
  });

  group('ChatMessage', () {
    test('isMine checks sender', () {
      final message = ChatMessage(
        id: 'm1',
        senderId: 'me',
        text: 'Hello',
        createdAt: DateTime(2026, 12, 21),
      );
      expect(message.isMine('me'), isTrue);
      expect(message.isMine('other'), isFalse);
      expect(message.type, ChatMessageType.text);
      expect(message.status, ChatMessageStatus.sent);
    });

    test('previewLabel covers all message types for reply quotes', () {
      final at = DateTime(2026, 12, 21);
      expect(
        ChatMessage(id: '1', senderId: 'a', text: 'Hi', createdAt: at)
            .previewLabel,
        'Hi',
      );
      expect(
        ChatMessage(
          id: '2',
          senderId: 'a',
          type: ChatMessageType.voice,
          voiceDuration: const Duration(seconds: 42),
          createdAt: at,
        ).previewLabel,
        'Voice message (0:42)',
      );
      expect(
        ChatMessage(
          id: '3',
          senderId: 'a',
          type: ChatMessageType.file,
          fileName: 'chat-ui-final.pdf',
          createdAt: at,
        ).previewLabel,
        'chat-ui-final.pdf',
      );
      expect(
        ChatMessage(
          id: '4',
          senderId: 'a',
          type: ChatMessageType.image,
          createdAt: at,
        ).previewLabel,
        'Photo',
      );
    });

    test('copyWith updates status only', () {
      final message = ChatMessage(
        id: 'm1',
        senderId: 'me',
        text: 'Hello',
        createdAt: DateTime(2026, 12, 21),
      );
      final seen = message.copyWith(status: ChatMessageStatus.seen);
      expect(seen.status, ChatMessageStatus.seen);
      expect(seen.text, 'Hello');
    });
  });

  group('ChatTheme', () {
    test('factories set style and brightness', () {
      expect(ChatTheme.whatsapp().style, ChatStyle.whatsapp);
      expect(ChatTheme.telegram(brightness: Brightness.dark).isDark, isTrue);
      expect(ChatTheme.minimal().isDark, isFalse);
      expect(ChatTheme.of(ChatStyle.telegram).style, ChatStyle.telegram);
    });
  });

  testWidgets('ChatBubble renders text and ticks', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatBubble(
            message: ChatMessage(
              id: 'm1',
              senderId: 'me',
              text: 'Hello Akku',
              createdAt: DateTime(2026, 12, 21, 9, 30),
              status: ChatMessageStatus.seen,
            ),
            isMe: true,
            theme: ChatTheme.whatsapp(),
          ),
        ),
      ),
    );
    expect(find.text('Hello Akku'), findsOneWidget);
    expect(find.byIcon(Icons.done_all_rounded), findsOneWidget);
  });
}
