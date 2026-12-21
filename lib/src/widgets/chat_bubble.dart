import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../theme/chat_theme.dart';

String _timeLabel(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  final ampm = t.hour < 12 ? 'AM' : 'PM';
  return '$h:$m $ampm';
}

/// One message bubble. Handles text, image, voice and file,
/// quoted replies, time and sent/delivered/seen ticks. RTL aware:
/// my messages align to the end side, others to the start side.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.theme,
    this.onTap,
    this.onLongPress,
  });

  final ChatMessage message;
  final bool isMe;
  final ChatTheme theme;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  Widget _ticks(Color textColor) {
    final muted = textColor.withValues(alpha: 0.45);
    switch (message.status) {
      case ChatMessageStatus.sending:
        return Icon(Icons.access_time_rounded, size: 14, color: muted);
      case ChatMessageStatus.sent:
        return Icon(Icons.check_rounded, size: 16, color: muted);
      case ChatMessageStatus.delivered:
        return Icon(Icons.done_all_rounded, size: 16, color: muted);
      case ChatMessageStatus.seen:
        return Icon(Icons.done_all_rounded,
            size: 16, color: theme.seenTickColor);
    }
  }

  TextStyle _bodyStyle(BuildContext context, Color textColor) =>
      theme.textStyle(context, 
        color: textColor,
        fontSize: 15.5,
        height: 1.35,
        letterSpacing: -0.1,
      );

  Widget _iconBadge(IconData icon) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: theme.accentColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: theme.accentColor, size: 21),
    );
  }

  Widget _content(BuildContext context, Color textColor) {
    switch (message.type) {
      case ChatMessageType.image:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.mediaUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  message.mediaUrl!,
                  width: 240,
                  height: 170,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 240,
                    height: 170,
                    color: theme.accentColor.withValues(alpha: 0.12),
                    child: Icon(Icons.image_outlined,
                        size: 40, color: theme.accentColor),
                  ),
                ),
              ),
            if (message.text != null && message.text!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Text(message.text!, style: _bodyStyle(context, textColor)),
              ),
          ],
        );
      case ChatMessageType.voice:
        final d = message.voiceDuration ?? Duration.zero;
        final label =
            '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: theme.accentColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: theme.accentColor.withValues(alpha: 0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            // Static waveform bars with a played/unplayed split.
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: List.generate(20, (i) {
                final h = 5.0 + ((i * 7 + 3) % 15);
                return Container(
                  width: 3,
                  height: h,
                  margin: const EdgeInsets.symmetric(horizontal: 1.2),
                  decoration: BoxDecoration(
                    color: i < 7
                        ? theme.accentColor
                        : textColor.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              }),
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: theme.textStyle(context, 
                color: textColor.withValues(alpha: 0.65),
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        );
      case ChatMessageType.file:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _iconBadge(Icons.insert_drive_file_rounded),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.fileName ?? 'File',
                    style: _bodyStyle(context, textColor)
                        .copyWith(fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (message.fileSizeLabel != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        message.fileSizeLabel!,
                        style: theme.textStyle(context, 
                          color: textColor.withValues(alpha: 0.55),
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      case ChatMessageType.text:
        return Text(message.text ?? '', style: _bodyStyle(context, textColor));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    // In RTL, "end" is the left side.
    final alignment = isMe
        ? (isRtl ? Alignment.centerLeft : Alignment.centerRight)
        : (isRtl ? Alignment.centerRight : Alignment.centerLeft);
    final bubbleColor = isMe ? theme.myBubbleColor : theme.otherBubbleColor;
    final textColor = isMe ? theme.myTextColor : theme.otherTextColor;
    final r = theme.bubbleRadius;
    const tail = 4.0;
    final pageWidth =
        MediaQuery.of(context).size.width.clamp(0.0, 480.0).toDouble();

    return Align(
      alignment: alignment,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          constraints: BoxConstraints(maxWidth: pageWidth * 0.78),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2.5),
          padding: const EdgeInsets.fromLTRB(11, 8, 11, 7),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(r),
              topRight: Radius.circular(r),
              bottomLeft: Radius.circular(isMe != isRtl ? r : tail),
              bottomRight: Radius.circular(isMe != isRtl ? tail : r),
            ),
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor,
                blurRadius: 5,
                offset: const Offset(0, 1.5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message.replyTo != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 7),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: theme.isDark
                        ? Colors.white.withValues(alpha: 0.07)
                        : Colors.black.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(9),
                    border: Border(
                      left: isRtl
                          ? BorderSide.none
                          : BorderSide(color: theme.accentColor, width: 3.5),
                      right: isRtl
                          ? BorderSide(color: theme.accentColor, width: 3.5)
                          : BorderSide.none,
                    ),
                  ),
                  child: Text(
                    message.replyTo!.previewLabel,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textStyle(context, 
                      color: textColor.withValues(alpha: 0.72),
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                ),
              _content(context, textColor),
              const SizedBox(height: 3),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _timeLabel(message.createdAt),
                      style: theme.textStyle(context, 
                        color: textColor.withValues(alpha: 0.5),
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 4),
                      _ticks(textColor),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
