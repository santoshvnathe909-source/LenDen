import 'package:flutter/material.dart';
import '../theme.dart';

// ── Language Switcher ─────────────────────────────────────────────────────────
class LangSwitcher extends StatelessWidget {
  final String current;
  final ValueChanged<String> onChanged;
  const LangSwitcher({super.key, required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final entry in [('en', 'EN'), ('hi', 'हि'), ('mr', 'म')])
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: GestureDetector(
              onTap: () => onChanged(entry.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: current == entry.$1 ? kAmber : Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: current == entry.$1 ? kAmber : Colors.white.withValues(alpha: 0.25),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  entry.$2,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: current == entry.$1 ? kInk : Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Section Title ─────────────────────────────────────────────────────────────
class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Syne',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: kInkSoft,
          ),
        ),
      );
}

// ── Stat Card ─────────────────────────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;
  final Color bg;
  const StatCard({
    super.key,
    required this.value,
    required this.label,
    this.valueColor = kInk,
    this.bg = kWhite,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: TextStyle(
                    fontFamily: 'Syne',
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: valueColor)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 10, color: kInkSoft)),
          ],
        ),
      );
}

// ── Balance Card ──────────────────────────────────────────────────────────────
class BalanceCard extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;
  const BalanceCard({super.key, required this.label, required this.value, this.trailing});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1A1209), Color(0xFF3D2A0A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6), fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value,
                    style: const TextStyle(
                        fontFamily: 'Syne',
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: kAmberLight)),
              ],
            ),
            if (trailing != null) trailing!,
          ],
        ),
      );
}

// ── Chip ──────────────────────────────────────────────────────────────────────
class StatusChip extends StatelessWidget {
  final String label;
  final bool isActive;
  const StatusChip({super.key, required this.label, required this.isActive});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? kGreenLight : const Color(0xFFFDECEA),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isActive ? kGreen : kRed,
          ),
        ),
      );
}

// ── Toast ─────────────────────────────────────────────────────────────────────
void showAppToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('✓  $message',
          style: const TextStyle(fontWeight: FontWeight.w600)),
      backgroundColor: kInk,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(seconds: 2),
    ),
  );
}

// ── Primary Button ────────────────────────────────────────────────────────────
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color? color;
  final Color? textColor;
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? kAmber,
            foregroundColor: textColor ?? kInk,
          ),
          child: Text(label),
        ),
      );
}

// ── Section Card ─────────────────────────────────────────────────────────────
class SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> rows;
  const SectionCard({super.key, required this.title, required this.rows});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title.toUpperCase(),
                style: const TextStyle(
                    fontFamily: 'Syne',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: kInkSoft,
                    letterSpacing: 0.5)),
            const SizedBox(height: 12),
            ...rows,
          ],
        ),
      );
}

// ── Report Row ────────────────────────────────────────────────────────────────
class ReportRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const ReportRow({super.key, required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: const TextStyle(fontSize: 14, color: kInkSoft)),
                Text(value,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: valueColor ?? kInk)),
              ],
            ),
          ),
          const Divider(height: 1, color: kBorder),
        ],
      );
}
