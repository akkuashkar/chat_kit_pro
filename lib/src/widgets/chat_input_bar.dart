import 'package:flutter/material.dart';

import '../theme/chat_theme.dart';

/// Message input bar: emoji, attach, text field, mic/send switch.
/// Shows a quoted-reply preview when [replyToText] is set.
class ChatInputBar extends StatefulWidget {
  const ChatInputBar({
    super.key,
    required this.theme,
    this.onSend,
    this.onAttach,
    this.onEmoji,
    this.onVoice,
    this.hintText = 'Message',
    this.replyToText,
    this.replyToIcon,
    this.onCancelReply,
    this.focusNode,
  });

  final ChatTheme theme;
  final void Function(String text)? onSend;
  final VoidCallback? onAttach;
  final VoidCallback? onEmoji;
  final VoidCallback? onVoice;
  final String hintText;
  final String? replyToText;

  /// Optional icon shown before [replyToText], e.g. mic for a voice
  /// message or file icon for a document reply.
  final IconData? replyToIcon;
  final VoidCallback? onCancelReply;

  /// Optional external focus node for the text field. Lets the parent
  /// (e.g. [ChatScreen] after swipe-to-reply) move keyboard/cursor
  /// focus into the input. If null, an internal node is used.
  final FocusNode? focusNode;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final _controller = TextEditingController();
  late final FocusNode _focusNode;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    // Only dispose a node we created; an external node is owned by
    // the parent.
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend?.call(text);
    _controller.clear();
    setState(() => _hasText = false);
    // Keep keyboard/cursor in the input after sending.
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.replyToText != null)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsetsDirectional.fromSTEB(14, 10, 6, 10),
                decoration: BoxDecoration(
                  color: theme.inputFillColor,
                  borderRadius: BorderRadius.circular(16),
                  border: BorderDirectional(
                    start: BorderSide(color: theme.accentColor, width: 3.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor,
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    if (widget.replyToIcon != null) ...[
                      Icon(widget.replyToIcon,
                          size: 18, color: theme.accentColor),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        widget.replyToText!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textStyle(context, 
                          color: theme.onSurfaceColor
                              .withValues(alpha: 0.8),
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: Icon(Icons.close_rounded,
                          size: 19, color: theme.secondaryTextColor),
                      onPressed: widget.onCancelReply,
                    ),
                  ],
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 50),
                    decoration: BoxDecoration(
                      color: theme.inputFillColor,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: theme.dividerColor.withValues(alpha: 0.7),
                        width: 0.7,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: theme.shadowColor,
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.emoji_emotions_outlined,
                            color: theme.inputIconColor,
                            size: 24,
                          ),
                          onPressed: widget.onEmoji,
                        ),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            textInputAction: TextInputAction.newline,
                            minLines: 1,
                            maxLines: 5,
                            textCapitalization:
                                TextCapitalization.sentences,
                            cursorColor: theme.accentColor,
                            style: theme.textStyle(context, 
                              color: theme.onSurfaceColor,
                              fontSize: 16,
                              height: 1.3,
                            ),
                            onChanged: (v) => setState(
                                () => _hasText = v.trim().isNotEmpty),
                            decoration: InputDecoration(
                              hintText: widget.hintText,
                              hintStyle: theme.textStyle(context, 
                                color: theme.secondaryTextColor,
                                fontSize: 16,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.attach_file_rounded,
                            color: theme.inputIconColor,
                            size: 23,
                          ),
                          onPressed: widget.onAttach,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _hasText ? _send : widget.onVoice,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          theme.accentColor,
                          Color.lerp(theme.accentColor, Colors.black, 0.22)!,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: theme.accentColor.withValues(alpha: 0.45),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        _hasText ? Icons.send_rounded : Icons.mic_rounded,
                        key: ValueKey(_hasText),
                        color: Colors.white,
                        size: 23,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
