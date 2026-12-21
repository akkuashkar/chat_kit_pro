import 'package:flutter/material.dart';

enum ChatStyle { whatsapp, telegram, minimal }

/// Colours and shapes for chat_kit_pro widgets.
///
/// The core fields are set by the [ChatTheme.whatsapp],
/// [ChatTheme.telegram] and [ChatTheme.minimal] factories. Derived
/// surface colours (headers, search, input, dividers…) are exposed as
/// getters so every widget stays visually consistent in dark and light.
class ChatTheme {
  const ChatTheme({
    required this.style,
    required this.brightness,
    required this.backgroundColor,
    required this.myBubbleColor,
    required this.otherBubbleColor,
    required this.myTextColor,
    required this.otherTextColor,
    required this.accentColor,
    required this.seenTickColor,
    required this.bubbleRadius,
  });

  final ChatStyle style;
  final Brightness brightness;
  final Color backgroundColor;
  final Color myBubbleColor;
  final Color otherBubbleColor;
  final Color myTextColor;
  final Color otherTextColor;
  final Color accentColor;
  final Color seenTickColor;
  final double bubbleRadius;

  bool get isDark => brightness == Brightness.dark;

  // --- Derived premium surface colours -------------------------------------

  /// Screen / list surface behind headers and rows.
  Color get surfaceColor {
    if (isDark) {
      return switch (style) {
        ChatStyle.whatsapp => const Color(0xFF0B141A),
        ChatStyle.telegram => const Color(0xFF17212B),
        ChatStyle.minimal => const Color(0xFF101010),
      };
    }
    return Colors.white;
  }

  /// Primary text on [surfaceColor].
  Color get onSurfaceColor =>
      isDark ? const Color(0xFFE9EDEF) : const Color(0xFF111B21);

  /// Secondary / muted text (subtitles, hints, timestamps).
  Color get secondaryTextColor {
    if (isDark) return const Color(0xFF8696A0);
    return switch (style) {
      ChatStyle.whatsapp => const Color(0xFF667781),
      ChatStyle.telegram => const Color(0xFF707579),
      ChatStyle.minimal => const Color(0xFF8A8A8E),
    };
  }

  Color get dividerColor =>
      isDark ? const Color(0xFF222D34) : const Color(0xFFE9EDEF);

  /// App-bar background. Modern WhatsApp/Telegram use a clean surface
  /// header; minimal keeps a statement black header in light mode.
  Color get headerColor {
    if (isDark) {
      return switch (style) {
        ChatStyle.whatsapp => const Color(0xFF1F2C34),
        ChatStyle.telegram => const Color(0xFF17212B),
        ChatStyle.minimal => const Color(0xFF161616),
      };
    }
    return style == ChatStyle.minimal ? const Color(0xFF111111) : Colors.white;
  }

  Color get headerTextColor =>
      (isDark || style == ChatStyle.minimal)
          ? Colors.white
          : const Color(0xFF111B21);

  Color get headerSubTextColor {
    if (isDark) return const Color(0xFFAEBAC1);
    if (style == ChatStyle.minimal) return const Color(0xFFD4AF37);
    return secondaryTextColor;
  }

  /// WhatsApp-standard grey search pill fill.
  Color get searchFillColor =>
      isDark ? const Color(0xFF202C33) : const Color(0xFFF0F2F5);

  Color get inputFillColor {
    if (isDark) {
      return style == ChatStyle.telegram
          ? const Color(0xFF17212B)
          : const Color(0xFF1F2C34);
    }
    return Colors.white;
  }

  Color get inputIconColor => secondaryTextColor;

  /// Soft shadow tint used under bubbles, pills and headers.
  Color get shadowColor =>
      Colors.black.withValues(alpha: isDark ? 0.35 : 0.08);

  /// Backdrop shown around the centred 480-wide page on wide screens.
  Color get pageBackdropColor =>
      isDark ? const Color(0xFF0A0F13) : const Color(0xFFD8DEE3);

  /// Two-stop gradient for initial avatars, picked deterministically
  /// from [seed] (usually the user id or name) so each contact keeps
  /// a stable, rich colour.
  List<Color> avatarGradient(String seed) {
    const palettes = <List<Color>>[
      [Color(0xFF00A884), Color(0xFF008069)],
      [Color(0xFF229ED9), Color(0xFF1B7FB8)],
      [Color(0xFF7C5CFF), Color(0xFF5B3DF0)],
      [Color(0xFFFF7A59), Color(0xFFE85D3D)],
      [Color(0xFFEC407A), Color(0xFFC2185B)],
      [Color(0xFFFFB300), Color(0xFFF08C00)],
      [Color(0xFF26A69A), Color(0xFF00897B)],
      [Color(0xFF5C6BC0), Color(0xFF3949AB)],
    ];
    var hash = 0;
    for (final unit in seed.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return palettes[hash % palettes.length];
  }

  /// Premium typography helper: inherits the app's font family from
  /// [Theme] (set e.g. via google_fonts in your app — the package
  /// itself stays dependency-free), falling back to a refined system
  /// stack. Widgets use this for every text style.
  TextStyle textStyle(
    BuildContext context, {
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) {
    final base = Theme.of(context).textTheme.bodyMedium;
    return TextStyle(
      fontFamily: base?.fontFamily,
      fontFamilyFallback: base?.fontFamilyFallback ??
          const [
            'Plus Jakarta Sans',
            'Inter',
            'SF Pro Text',
            'Roboto',
            'Segoe UI',
            'Helvetica Neue',
            'Arial',
            'sans-serif',
          ],
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  factory ChatTheme.whatsapp({Brightness brightness = Brightness.light}) {
    final dark = brightness == Brightness.dark;
    return ChatTheme(
      style: ChatStyle.whatsapp,
      brightness: brightness,
      backgroundColor: dark ? const Color(0xFF0B141A) : const Color(0xFFE9E2D8),
      myBubbleColor: dark ? const Color(0xFF005C4B) : const Color(0xFFD9FDD3),
      otherBubbleColor: dark ? const Color(0xFF1F2C34) : Colors.white,
      myTextColor: dark ? const Color(0xFFE9EDEF) : const Color(0xFF111B21),
      otherTextColor: dark ? const Color(0xFFE9EDEF) : const Color(0xFF111B21),
      accentColor: dark ? const Color(0xFF00A884) : const Color(0xFF008069),
      seenTickColor: const Color(0xFF53BDEB),
      bubbleRadius: 12,
    );
  }

  factory ChatTheme.telegram({Brightness brightness = Brightness.light}) {
    final dark = brightness == Brightness.dark;
    return ChatTheme(
      style: ChatStyle.telegram,
      brightness: brightness,
      backgroundColor: dark ? const Color(0xFF0E1621) : const Color(0xFFDCE6F0),
      myBubbleColor: dark ? const Color(0xFF2B5278) : const Color(0xFFEFFDDE),
      otherBubbleColor: dark ? const Color(0xFF182533) : Colors.white,
      myTextColor: dark ? Colors.white : const Color(0xFF111B21),
      otherTextColor: dark ? Colors.white : const Color(0xFF111B21),
      accentColor: const Color(0xFF229ED9),
      seenTickColor: const Color(0xFF4FAE4E),
      bubbleRadius: 16,
    );
  }

  factory ChatTheme.minimal({Brightness brightness = Brightness.light}) {
    final dark = brightness == Brightness.dark;
    return ChatTheme(
      style: ChatStyle.minimal,
      brightness: brightness,
      backgroundColor: dark ? const Color(0xFF0D0D0D) : const Color(0xFFF4F4F6),
      myBubbleColor: dark ? const Color(0xFFD4AF37) : const Color(0xFF111111),
      otherBubbleColor: dark ? const Color(0xFF1E1E1E) : Colors.white,
      myTextColor: dark ? const Color(0xFF111111) : Colors.white,
      otherTextColor: dark ? const Color(0xFFF2F2F2) : const Color(0xFF111B21),
      accentColor: const Color(0xFFC9A227),
      seenTickColor: const Color(0xFFC9A227),
      bubbleRadius: 20,
    );
  }

  factory ChatTheme.of(ChatStyle style,
      {Brightness brightness = Brightness.light}) {
    switch (style) {
      case ChatStyle.whatsapp:
        return ChatTheme.whatsapp(brightness: brightness);
      case ChatStyle.telegram:
        return ChatTheme.telegram(brightness: brightness);
      case ChatStyle.minimal:
        return ChatTheme.minimal(brightness: brightness);
    }
  }
}
