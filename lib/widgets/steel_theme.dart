import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Steel counter palette from the shop-desk visual system.
class Steel {
  static const Color ink = Color(0xFF15170F);
  static const Color inkDeep = Color(0xFF101208);
  static const Color panel = Color(0xFF1D2017);
  static const Color steel = Color(0xFF2B2F25);
  static const Color steelHi = Color(0xFF3D4236);
  static const Color line = Color(0xFF3B4033);
  static const Color paper = Color(0xFFE9FF45);
  static const Color paperHi = Color(0xFFF3FF78);
  static const Color onPaper = Color(0xFF17190B);
  static const Color onPaperMuted = Color(0xFF4A4F22);
  static const Color text = Color(0xFFF0F4E2);
  static const Color muted = Color(0xFFA9B09B);
  static const Color dim = Color(0xFF8B947D);
  static const Color ok = Color(0xFFB8F26A);
  static const Color error = Color(0xFFFF9D78);

  static const String fontFamily = 'monospace';

  static String money(num amount) {
    return 'NGN ${NumberFormat('#,##0.00').format(amount)}';
  }

  static String amount(num value) {
    return NumberFormat('#,##0.00').format(value);
  }

  static ThemeData theme() {
    const text = TextStyle(fontFamily: fontFamily, color: Steel.text);
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: ink,
      canvasColor: ink,
      primaryColor: paper,
      dividerColor: line,
      splashColor: paper.withValues(alpha: 0.12),
      highlightColor: paper.withValues(alpha: 0.08),
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: paper,
        onPrimary: onPaper,
        secondary: paperHi,
        onSecondary: onPaper,
        error: error,
        onError: ink,
        surface: panel,
        onSurface: Steel.text,
        outline: line,
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: fontFamily,
        bodyColor: Steel.text,
        displayColor: Steel.text,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: steel,
        foregroundColor: Steel.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: Steel.text,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: panel,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(3),
          side: const BorderSide(color: line),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Color(0xFF23261C),
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: Steel.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: muted,
          fontSize: 13,
          height: 1.45,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: paper,
          foregroundColor: onPaper,
          disabledBackgroundColor: const Color(0xFF2C3025),
          disabledForegroundColor: dim,
          elevation: 0,
          minimumSize: const Size(44, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            fontSize: 13,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: muted,
          minimumSize: const Size(44, 50),
          side: const BorderSide(color: line),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            fontSize: 12,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: paper,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inkDeep.withValues(alpha: 0.55),
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          color: muted,
          fontSize: 12,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: const TextStyle(fontFamily: fontFamily, color: dim),
        helperStyle: const TextStyle(fontFamily: fontFamily, color: dim, fontSize: 12),
        errorStyle: const TextStyle(fontFamily: fontFamily, color: error),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: paper, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: error, width: 1.4),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: paper,
        textColor: Steel.text,
        subtitleTextStyle: TextStyle(fontFamily: fontFamily, color: muted, fontSize: 12),
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: Steel.text,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      dividerTheme: const DividerThemeData(color: line, thickness: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: paper),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: paper,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: onPaper,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xFF23261C),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: panel,
        indicatorColor: paper,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: selected ? paper : muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? onPaper : muted, size: 22);
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return paper;
          return Colors.transparent;
        }),
        checkColor: const WidgetStatePropertyAll(onPaper),
        side: const BorderSide(color: line, width: 1.4),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return paper;
          return muted;
        }),
      ),
      iconTheme: const IconThemeData(color: paper),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: paper,
        selectionColor: Color(0x66E9FF45),
        selectionHandleColor: paper,
      ),
      extensions: const [],
    ).copyWith(
      textTheme: base.textTheme
          .apply(fontFamily: fontFamily, bodyColor: Steel.text, displayColor: Steel.text)
          .copyWith(
            bodyMedium: text.copyWith(fontSize: 14, height: 1.45),
            bodySmall: text.copyWith(fontSize: 12, color: muted, height: 1.4),
          ),
    );
  }
}

class SteelCounterBar extends StatelessWidget {
  final String mark;

  const SteelCounterBar({super.key, this.mark = 'COUNTER'});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: const BoxDecoration(
        color: Steel.steel,
        border: Border(bottom: BorderSide(color: Color(0xFF0D0F09))),
      ),
      child: Row(
        children: [
          const Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'ZARAC',
                  style: TextStyle(
                    fontFamily: Steel.fontFamily,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                    fontSize: 13,
                    color: Steel.text,
                  ),
                ),
                TextSpan(
                  text: '/',
                  style: TextStyle(
                    fontFamily: Steel.fontFamily,
                    fontWeight: FontWeight.w700,
                    color: Steel.paper,
                    fontSize: 13,
                  ),
                ),
                TextSpan(
                  text: 'FINANCE',
                  style: TextStyle(
                    fontFamily: Steel.fontFamily,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.8,
                    fontSize: 10,
                    color: Steel.muted,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Container(
            height: 24,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              border: Border.all(color: Steel.paper.withValues(alpha: 0.4)),
            ),
            child: Text(
              mark,
              style: const TextStyle(
                fontFamily: Steel.fontFamily,
                color: Steel.paper,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SteelPriceTag extends StatelessWidget {
  final String device;
  final String kind;
  final double balance;
  final String leftNote;
  final String rightNote;

  const SteelPriceTag({
    super.key,
    required this.device,
    required this.balance,
    this.kind = 'HANDSET FINANCE',
    required this.leftNote,
    required this.rightNote,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF4B5042), Color(0xFF2E3227), Color(0xFF23261D)],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Transform.rotate(
          angle: -0.01,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
            decoration: BoxDecoration(
              color: Steel.paper,
              borderRadius: BorderRadius.circular(3),
              boxShadow: const [
                BoxShadow(color: Color(0xB8000000), offset: Offset(0, 10), blurRadius: 18),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        device,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: Steel.fontFamily,
                          color: Steel.onPaper,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      kind,
                      style: const TextStyle(
                        fontFamily: Steel.fontFamily,
                        color: Steel.onPaperMuted,
                        fontWeight: FontWeight.w700,
                        fontSize: 9,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'OUTSTANDING BALANCE',
                  style: TextStyle(
                    fontFamily: Steel.fontFamily,
                    color: Steel.onPaperMuted,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(
                          text: 'NGN ',
                          style: TextStyle(
                            fontFamily: Steel.fontFamily,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Steel.onPaper,
                          ),
                        ),
                        TextSpan(
                          text: Steel.amount(balance),
                          style: const TextStyle(
                            fontFamily: Steel.fontFamily,
                            fontSize: 40,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1,
                            color: Steel.onPaper,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(height: 1, color: Steel.onPaper.withValues(alpha: 0.28)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        leftNote,
                        style: const TextStyle(
                          fontFamily: Steel.fontFamily,
                          color: Steel.onPaper,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    Text(
                      rightNote,
                      style: const TextStyle(
                        fontFamily: Steel.fontFamily,
                        color: Steel.onPaper,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SteelReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool mark;

  const SteelReceiptRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.mark = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = valueColor ?? Steel.text;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: Steel.fontFamily,
              color: Steel.muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.3,
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              height: 1,
              color: const Color(0xFF4A4F40),
            ),
          ),
          if (mark)
            Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.only(right: 6),
              color: color,
            ),
          Text(
            value,
            style: TextStyle(
              fontFamily: Steel.fontFamily,
              color: color,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class SteelLockBand extends StatelessWidget {
  final bool open;
  final String state;
  final String chip;
  final String note;

  const SteelLockBand({
    super.key,
    required this.open,
    required this.state,
    required this.chip,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    final accent = open ? Steel.ok : Steel.paper;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: open ? Steel.ok.withValues(alpha: 0.5) : Steel.line),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2F3329), Color(0xFF22251C)],
        ),
      ),
      child: Row(
        children: [
          SteelPadlock(open: open),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      state,
                      style: TextStyle(
                        fontFamily: Steel.fontFamily,
                        color: accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        letterSpacing: 1.1,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(color: Steel.muted),
                      ),
                      child: Text(
                        chip,
                        style: const TextStyle(
                          fontFamily: Steel.fontFamily,
                          color: Steel.muted,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  note,
                  style: const TextStyle(
                    fontFamily: Steel.fontFamily,
                    color: Steel.muted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Release code stays blank unless [cleared] is true.
class SteelReleaseBlock extends StatelessWidget {
  final bool cleared;
  final String code;
  final String withheldNote;
  final String clearedNote;

  const SteelReleaseBlock({
    super.key,
    required this.cleared,
    this.code = '',
    this.withheldNote = 'Fills only when the balance reaches zero.',
    this.clearedNote = 'Balance is zero. The code can be entered now.',
  });

  @override
  Widget build(BuildContext context) {
    final shown = cleared ? code.trim() : '';
    final live = cleared && shown.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'RELEASE CODE',
              style: TextStyle(
                fontFamily: Steel.fontFamily,
                color: Steel.muted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                border: Border.all(
                  color: live ? Steel.ok.withValues(alpha: 0.55) : Steel.line,
                ),
              ),
              child: Text(
                live ? 'READY' : (cleared ? 'CLEARED' : 'WITHHELD'),
                style: TextStyle(
                  fontFamily: Steel.fontFamily,
                  color: live ? Steel.ok : Steel.dim,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: live ? Steel.paper.withValues(alpha: 0.07) : const Color(0x59100B06),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(
              color: live ? Steel.paper : Steel.line,
              style: live ? BorderStyle.solid : BorderStyle.solid,
            ),
          ),
          child: Row(
            children: [
              Icon(
                live ? Icons.lock_open : Icons.lock_outline,
                size: 16,
                color: live ? Steel.paper : Steel.dim,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  shown.isEmpty ? '— — — — — —' : shown,
                  style: TextStyle(
                    fontFamily: Steel.fontFamily,
                    color: shown.isEmpty ? Steel.dim : Steel.text,
                    fontSize: shown.isEmpty ? 16 : 18,
                    fontWeight: shown.isEmpty ? FontWeight.w400 : FontWeight.w700,
                    letterSpacing: shown.isEmpty ? 3 : 1.6,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          cleared ? clearedNote : withheldNote,
          style: const TextStyle(
            fontFamily: Steel.fontFamily,
            color: Steel.dim,
            fontSize: 11,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class SteelPadlock extends StatelessWidget {
  final bool open;
  const SteelPadlock({super.key, this.open = false});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(44, 52),
      painter: _PadlockPainter(open: open),
    );
  }
}

class _PadlockPainter extends CustomPainter {
  final bool open;
  _PadlockPainter({required this.open});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 48;
    final sy = size.height / 56;
    canvas.save();
    canvas.scale(sx, sy);
    if (open) {
      canvas.translate(2, -2);
    }
    final shackle = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFC9D1B6);
    final path = Path()
      ..moveTo(14, 25)
      ..lineTo(14, 17)
      ..arcToPoint(const Offset(34, 17), radius: const Radius.circular(10), largeArc: false)
      ..lineTo(34, 25);
    if (open) {
      canvas.save();
      canvas.translate(34, 26);
      canvas.rotate(0.16);
      canvas.translate(-34, -26);
      canvas.drawPath(path, shackle);
      canvas.restore();
    } else {
      canvas.drawPath(path, shackle);
    }
    canvas.restore();
    canvas.save();
    canvas.scale(sx, sy);
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(7, 24, 34, 27),
      const Radius.circular(3),
    );
    canvas.drawRRect(body, Paint()..color = open ? Steel.ok : Steel.paper);
    canvas.drawCircle(const Offset(24, 36), 3.5, Paint()..color = const Color(0xFF171910));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PadlockPainter oldDelegate) => oldDelegate.open != open;
}

class SteelSectionLabel extends StatelessWidget {
  final String text;
  const SteelSectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontFamily: Steel.fontFamily,
          color: Steel.muted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}
