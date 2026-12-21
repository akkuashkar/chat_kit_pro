# chat_kit_pro

Premium Flutter chat UI kit — WhatsApp / Telegram style chat list and chat
screen, dark & light themes, and full RTL (Arabic) support. No extra
dependencies.

## Screenshots

| Premium chat UI | Dark mode | Chat list |
| --- | --- | --- |
| ![Premium chat UI](https://raw.githubusercontent.com/akkuashkar/chat_kit_pro/main/screenshots/promo-1.png) | ![Dark mode](https://raw.githubusercontent.com/akkuashkar/chat_kit_pro/main/screenshots/promo-2.png) | ![Chat list](https://raw.githubusercontent.com/akkuashkar/chat_kit_pro/main/screenshots/promo-3.png) |

## Features

- Chat list screen with search, unread badges, online dot, typing state
- Chat screen with swipe-to-reply and quoted messages
- Message bubbles: text, image, voice (waveform), file
- Sent / delivered / seen ticks
- Typing indicator and date separators (Today / Yesterday)
- Input bar with emoji, attach, mic/send switch, reply preview
- Themes: `ChatTheme.whatsapp()`, `ChatTheme.telegram()`, `ChatTheme.minimal()`
- Dark and light variants, RTL-aware alignment

## Installation

```yaml
dependencies:
  chat_kit_pro: ^0.1.2
```

## Usage

```dart
import 'package:chat_kit_pro/chat_kit_pro.dart';
import 'package:flutter/material.dart';

final theme = ChatTheme.whatsapp(brightness: Brightness.light);

// Chat list
ChatListScreen(
  theme: theme,
  users: [
    ChatUser(
      id: 'u1',
      name: 'Sara Thomas',
      lastMessage: 'See you tomorrow!',
      lastMessageTime: DateTime.now(),
      unreadCount: 2,
      isOnline: true,
    ),
  ],
  onUserTap: (user) {
    // open ChatScreen
  },
);

// Chat screen
ChatScreen(
  theme: theme,
  currentUserId: 'me',
  user: const ChatUser(id: 'u1', name: 'Sara Thomas', isOnline: true),
  messages: [
    ChatMessage(
      id: 'm1',
      senderId: 'u1',
      text: 'Hello!',
      createdAt: DateTime.now(),
    ),
    ChatMessage(
      id: 'm2',
      senderId: 'me',
      text: 'Hi Sara!',
      createdAt: DateTime.now(),
      status: ChatMessageStatus.seen,
    ),
  ],
  onSend: (text, replyTo) {
    // save / send the message
  },
);
```

## Premium font

chat_kit_pro has no font dependency — every widget inherits your app's
font from `Theme`, with refined weights, sizes and letter-spacing built
in. Set a premium font once in your app and the whole chat UI picks it
up. With [google_fonts](https://pub.dev/packages/google_fonts):

```yaml
dependencies:
  google_fonts: ^6.2.1
```

```dart
MaterialApp(
  theme: ThemeData(
    textTheme: GoogleFonts.plusJakartaSansTextTheme(),
    // or: GoogleFonts.interTextTheme()
  ),
  home: ChatListScreen(/* ... */),
);
```

Or bundle any font in your `pubspec.yaml` and set
`ThemeData(fontFamily: 'YourFont')` — same result.

## RTL

Wrap your app in `Directionality(textDirection: TextDirection.rtl, ...)`
(or use an Arabic locale) and bubbles, ticks and reply borders flip
automatically.

## License

MIT — Muhammed Ashkar
