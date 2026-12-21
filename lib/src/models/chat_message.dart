enum ChatMessageType { text, image, voice, file }

enum ChatMessageStatus { sending, sent, delivered, seen }

/// A single chat message.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.createdAt,
    this.type = ChatMessageType.text,
    this.text,
    this.mediaUrl,
    this.fileName,
    this.fileSizeLabel,
    this.voiceDuration,
    this.status = ChatMessageStatus.sent,
    this.replyTo,
  });

  final String id;
  final String senderId;
  final DateTime createdAt;
  final ChatMessageType type;
  final String? text;

  /// Image URL, voice file URL, or file URL depending on [type].
  final String? mediaUrl;
  final String? fileName;
  final String? fileSizeLabel;
  final Duration? voiceDuration;
  final ChatMessageStatus status;

  /// The message this one replies to (quoted message), if any.
  final ChatMessage? replyTo;

  bool isMine(String currentUserId) => senderId == currentUserId;

  /// One-line label for quoted-reply previews (input bar + bubble quote).
  ///
  /// Non-text messages have no [text], so without this their reply
  /// preview would be empty: voice shows "Voice message", file shows
  /// its filename, image shows its caption or "Photo".
  String get previewLabel {
    switch (type) {
      case ChatMessageType.text:
        return (text == null || text!.isEmpty) ? 'Message' : text!;
      case ChatMessageType.image:
        return (text == null || text!.isEmpty) ? 'Photo' : text!;
      case ChatMessageType.voice:
        final d = voiceDuration;
        if (d == null) return 'Voice message';
        final label =
            '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
        return 'Voice message ($label)';
      case ChatMessageType.file:
        return fileName ?? 'File';
    }
  }

  ChatMessage copyWith({ChatMessageStatus? status, String? text}) {
    return ChatMessage(
      id: id,
      senderId: senderId,
      createdAt: createdAt,
      type: type,
      text: text ?? this.text,
      mediaUrl: mediaUrl,
      fileName: fileName,
      fileSizeLabel: fileSizeLabel,
      voiceDuration: voiceDuration,
      status: status ?? this.status,
      replyTo: replyTo,
    );
  }
}
