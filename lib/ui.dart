import 'package:flutter/material.dart';

/// Shared look for Ahmed Essam's offline apps.
const Color kBg = Color(0xFF06070D);
const Color kBg2 = Color(0xFF0C1020);

class S {
  const S(this.ar);
  final bool ar;
  String t(String en, String arText) => ar ? arText : en;
}

ThemeData appTheme(Color accent) {
  final b = ThemeData.dark(useMaterial3: true);
  return b.copyWith(
    scaffoldBackgroundColor: kBg,
    colorScheme: b.colorScheme.copyWith(primary: accent, secondary: accent, surface: kBg2),
    textTheme: b.textTheme.apply(bodyColor: const Color(0xFFE9ECF5), displayColor: Colors.white),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withOpacity(0.05),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.10))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.10))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: accent, width: 1.4)),
      labelStyle: const TextStyle(color: Color(0xFF9AA3B8)),
      hintStyle: const TextStyle(color: Color(0xFF6E778C)),
    ),
  );
}

class Screen extends StatelessWidget {
  const Screen({
    super.key,
    required this.title,
    required this.accent,
    required this.ar,
    required this.onLang,
    required this.child,
    this.actions = const <Widget>[],
  });
  final String title;
  final Color accent;
  final bool ar;
  final VoidCallback onLang;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [kBg, kBg2, kBg]),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
                  child: Row(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: accent.withOpacity(0.8), blurRadius: 14)],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: 0.6)),
                      ),
                      ...actions,
                      TextButton(
                        onPressed: onLang,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 36),
                          backgroundColor: Colors.white.withOpacity(0.06),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(ar ? 'EN' : 'ع',
                            style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFE9ECF5))),
                      ),
                    ],
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.pad = const EdgeInsets.all(16), this.accent});
  final Widget child;
  final EdgeInsets pad;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: pad,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.045),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: (accent ?? Colors.white).withOpacity(0.14)),
      ),
      child: child,
    );
  }
}

class Big extends StatelessWidget {
  const Big({super.key, required this.text, this.accent, this.size = 34});
  final String text;
  final Color? accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: TextStyle(fontSize: size, fontWeight: FontWeight.w900, height: 1.1, color: accent ?? Colors.white, letterSpacing: -0.5));
  }
}

class Label extends StatelessWidget {
  const Label(this.text, {super.key, this.accent});
  final String text;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Text(text.toUpperCase(),
        style: TextStyle(fontSize: 11, letterSpacing: 1.6, fontWeight: FontWeight.w700, color: accent ?? const Color(0xFF8C96AE)));
  }
}

class Solid extends StatelessWidget {
  const Solid({super.key, required this.label, required this.onTap, required this.accent, this.icon});
  final String label;
  final VoidCallback onTap;
  final Color accent;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.black,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 19), const SizedBox(width: 8)],
            Text(label),
          ],
        ),
      ),
    );
  }
}

class Bar extends StatelessWidget {
  const Bar({super.key, required this.value, required this.accent, this.height = 8});
  final double value;
  final Color accent;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: Colors.white.withOpacity(0.08),
        valueColor: AlwaysStoppedAnimation<Color>(accent),
      ),
    );
  }
}

String two(int n) => n.toString().padLeft(2, '0');
String iso(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';
String hhmm(DateTime d) => '${two(d.hour)}:${two(d.minute)}';
