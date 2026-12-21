import 'package:chat_kit_pro/chat_kit_pro.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  ChatStyle _style = ChatStyle.whatsapp;
  Brightness _brightness = Brightness.light;

  ChatTheme get _theme => ChatTheme.of(_style, brightness: _brightness);

  final _users = [
    ChatUser(
      id: 'u1',
      name: 'Sara Thomas',
      lastMessage: 'Perfect, see you tomorrow at 10!',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
      unreadCount: 2,
      isOnline: true,
    ),
    ChatUser(
      id: 'u2',
      name: 'Ahmed Khan',
      lastMessage: 'Invoice sent, please check your email',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 42)),
      unreadCount: 1,
      isOnline: true,
    ),
    ChatUser(
      id: 'u3',
      name: 'Fatima Noor',
      lastMessage: 'typing…',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)),
      isTyping: true,
      isOnline: true,
    ),
    ChatUser(
      id: 'u4',
      name: 'Ravi Kumar',
      lastMessage: 'The new build is live on TestFlight 🚀',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    ChatUser(
      id: 'u5',
      name: 'Mariam Ali',
      lastMessage: 'Jazakallah khair!',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 6)),
      unreadCount: 5,
    ),
    ChatUser(
      id: 'u6',
      name: 'John Mathew',
      lastMessage: 'Perfect, see you tomorrow at 10!',
      lastMessageTime: DateTime.now().subtract(const Duration(days: 1)),
    ),
    ChatUser(
      id: 'u7',
      name: 'Design Team',
      lastMessage: 'Aisha: Final mockups are ready',
      lastMessageTime: DateTime.now().subtract(const Duration(days: 1, hours: 4)),
      unreadCount: 12,
    ),
    ChatUser(
      id: 'u8',
      name: 'Omar Farouk',
      lastMessage: 'Voice message · 0:42',
      lastMessageTime: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final dark = _brightness == Brightness.dark;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Premium typography for the demo. chat_kit_pro inherits the
      // app font, so any font set here flows into every widget.
      theme: ThemeData(
        brightness: _brightness,
        textTheme: GoogleFonts.plusJakartaSansTextTheme(
          dark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
        ),
      ),
      home: Builder(
        builder: (context) => Scaffold(
          body: ChatListScreen(
            users: _users,
            theme: _theme,
            onUserTap: (user) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ChatDemoPage(user: user, theme: _theme),
                ),
              );
            },
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: SizedBox(
              height: 64,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: dark
                                ? const Color(0xFF1F2C34)
                                : const Color(0xFFF0F2F5),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            children: [
                              for (final style in ChatStyle.values)
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _style = style),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                      decoration: BoxDecoration(
                                        color: _style == style
                                            ? _theme.accentColor
                                            : Colors.transparent,
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        style.name,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: _style == style
                                              ? Colors.white
                                              : _theme.secondaryTextColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        icon: Icon(dark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded),
                        color: _theme.secondaryTextColor,
                        onPressed: () => setState(() {
                          _brightness =
                              dark ? Brightness.light : Brightness.dark;
                        }),
                      ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ChatDemoPage extends StatefulWidget {
  const ChatDemoPage({super.key, required this.user, required this.theme});

  final ChatUser user;
  final ChatTheme theme;

  @override
  State<ChatDemoPage> createState() => _ChatDemoPageState();
}

class _ChatDemoPageState extends State<ChatDemoPage> {
  late final List<ChatMessage> _messages = [
    ChatMessage(
      id: 'm1',
      senderId: widget.user.id,
      text: 'Assalamu alaikum! Did you get a chance to review the design?',
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    ),
    ChatMessage(
      id: 'm2',
      senderId: 'me',
      text: 'Wa alaikum assalam! Yes, it looks really clean. '
          'Just a couple of small spacing tweaks.',
      createdAt:
          DateTime.now().subtract(const Duration(days: 1, hours: 1, minutes: 48)),
      status: ChatMessageStatus.seen,
    ),
    ChatMessage(
      id: 'm3',
      senderId: widget.user.id,
      type: ChatMessageType.file,
      fileName: 'chat-ui-final.pdf',
      fileSizeLabel: 'PDF · 2.4 MB',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    ChatMessage(
      id: 'm4',
      senderId: 'me',
      text: 'Got it, thank you! Sharing the update with the team now.',
      createdAt: DateTime.now().subtract(const Duration(hours: 2, minutes: 40)),
      status: ChatMessageStatus.seen,
    ),
    ChatMessage(
      id: 'm5',
      senderId: widget.user.id,
      type: ChatMessageType.voice,
      voiceDuration: const Duration(seconds: 42),
      createdAt: DateTime.now().subtract(const Duration(minutes: 55)),
    ),
    ChatMessage(
      id: 'm6',
      senderId: 'me',
      text: 'Perfect. Let us lock this version for release.',
      createdAt: DateTime.now().subtract(const Duration(minutes: 40)),
      status: ChatMessageStatus.delivered,
    ),
    ChatMessage(
      id: 'm7',
      senderId: widget.user.id,
      text: 'I am in Al Karama, Dubai.',
      createdAt: DateTime.now().subtract(const Duration(minutes: 18)),
    ),
    ChatMessage(
      id: 'm8',
      senderId: widget.user.id,
      text: 'Perfect, see you tomorrow at 10!',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ChatScreen(
      user: widget.user,
      currentUserId: 'me',
      messages: _messages,
      theme: widget.theme,
      isTyping: widget.user.isTyping,
      onSend: (text, replyTo) {
        setState(() {
          _messages.add(ChatMessage(
            id: 'm${_messages.length + 1}',
            senderId: 'me',
            text: text,
            createdAt: DateTime.now(),
            status: ChatMessageStatus.sent,
            replyTo: replyTo,
          ));
        });
      },
    );
  }
}
