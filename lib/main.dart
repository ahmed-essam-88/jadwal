import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ui.dart';

const _accent = Color(0xFFA78BFA);

void main() => runApp(const JadwalApp());

class JadwalApp extends StatelessWidget {
  const JadwalApp({super.key});
  @override
  Widget build(BuildContext context) =>
      MaterialApp(debugShowCheckedModeBanner: false, theme: appTheme(_accent), home: const Home());
}

class Cls {
  Cls(this.day, this.start, this.end, this.subject, this.room);
  int day;
  String start;
  String end;
  String subject;
  String room;
  Map<String, dynamic> toJson() => {'d': day, 's': start, 'e': end, 'u': subject, 'r': room};
  static Cls from(Map<String, dynamic> j) =>
      Cls(j['d'] as int, j['s'] as String, j['e'] as String, j['u'] as String, j['r'] as String);
}

const _en = ['Saturday', 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
const _arD = ['السبت', 'الأحد', 'الاتنين', 'التلات', 'الأربع', 'الخميس', 'الجمعة'];

int idxOf(DateTime d) => (d.weekday + 1) % 7;

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool ar = false;
  List<Cls> list = [];
  S get s => S(ar);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('jadwal.classes');
    setState(() {
      ar = p.getBool('jadwal.ar') ?? false;
      list = raw == null
          ? <Cls>[]
          : (jsonDecode(raw) as List).map((e) => Cls.from(e as Map<String, dynamic>)).toList();
    });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('jadwal.classes', jsonEncode(list.map((c) => c.toJson()).toList()));
  }

  Future<void> _add() async {
    final subj = TextEditingController();
    final room = TextEditingController();
    int day = idxOf(DateTime.now());
    TimeOfDay start = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay end = const TimeOfDay(hour: 10, minute: 0);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => Directionality(
          textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
          child: AlertDialog(
            backgroundColor: const Color(0xFF11141F),
            title: Text(s.t('New class', 'حصة جديدة')),
            content: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: subj, decoration: InputDecoration(labelText: s.t('Subject', 'المادة'))),
                const SizedBox(height: 10),
                TextField(
                    controller: room,
                    decoration: InputDecoration(labelText: s.t('Room (optional)', 'القاعة (اختياري)'))),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  value: day,
                  decoration: InputDecoration(labelText: s.t('Day', 'اليوم')),
                  items: List.generate(
                      7, (i) => DropdownMenuItem(value: i, child: Text(ar ? _arD[i] : _en[i]))),
                  onChanged: (v) => setD(() => day = v ?? day),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () async {
                        final t = await showTimePicker(context: ctx, initialTime: start);
                        if (t != null) setD(() => start = t);
                      },
                      child: Text('${s.t('From', 'من')} ${two(start.hour)}:${two(start.minute)}'),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () async {
                        final t = await showTimePicker(context: ctx, initialTime: end);
                        if (t != null) setD(() => end = t);
                      },
                      child: Text('${s.t('To', 'إلى')} ${two(end.hour)}:${two(end.minute)}'),
                    ),
                  ),
                ]),
              ]),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('Cancel', 'إلغاء'))),
              TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.t('Add', 'إضافة'))),
            ],
          ),
        ),
      ),
    );
    if (ok != true || subj.text.trim().isEmpty) return;
    setState(() => list.add(Cls(day, '${two(start.hour)}:${two(start.minute)}',
        '${two(end.hour)}:${two(end.minute)}', subj.text.trim(), room.text.trim())));
    _save();
  }

  Cls? get next {
    final now = DateTime.now();
    final today = idxOf(now);
    final mins = now.hour * 60 + now.minute;
    final sorted = [...list]..sort((a, b) => a.start.compareTo(b.start));
    for (var d = 0; d < 7; d++) {
      final day = (today + d) % 7;
      for (final c in sorted.where((c) => c.day == day)) {
        final parts = c.start.split(':');
        final m = int.parse(parts[0]) * 60 + int.parse(parts[1]);
        if (d > 0 || m >= mins) return c;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final n = next;
    final today = idxOf(DateTime.now());
    return Screen(
      title: 'JADWAL',
      accent: _accent,
      ar: ar,
      onLang: () {
        setState(() => ar = !ar);
        SharedPreferences.getInstance().then((p) => p.setBool('jadwal.ar', ar));
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Text(s.t('Your week, one page.', 'أسبوعك في صفحة.'),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, height: 1.15)),
          const SizedBox(height: 6),
          Text(
              s.t('Add each class once. The app keeps it on the right day and tells you what is next.',
                  'ضيف كل حصة مرة. التطبيق بيحفظها في يومها ويقولك الجاي إيه.'),
              style: const TextStyle(color: Color(0xFF9AA3B8), height: 1.5)),
          const SizedBox(height: 16),
          Panel(
            accent: _accent,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Label(s.t('Next up', 'الجاي'), accent: _accent),
              const SizedBox(height: 10),
              if (n == null)
                Text(s.t('No classes added yet.', 'مفيش حصص مضافة.'),
                    style: const TextStyle(color: Color(0xFF9AA3B8)))
              else ...[
                Text(n.subject, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(
                    '${ar ? _arD[n.day] : _en[n.day]} · ${n.start} - ${n.end}${n.room.isEmpty ? '' : ' · ${n.room}'}',
                    style: const TextStyle(color: Color(0xFF9AA3B8))),
              ],
            ]),
          ),
          const SizedBox(height: 16),
          Solid(label: s.t('Add a class', 'ضيف حصة'), accent: _accent, icon: Icons.add, onTap: _add),
          const SizedBox(height: 20),
          ...List.generate(7, (d) {
            final day = (today + d) % 7;
            final rows = list.where((c) => c.day == day).toList()
              ..sort((a, b) => a.start.compareTo(b.start));
            if (rows.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, right: 4, left: 4),
                  child: Row(children: [
                    Text(ar ? _arD[day] : _en[day],
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: d == 0 ? _accent : const Color(0xFFB9C2D6))),
                    if (d == 0) ...[
                      const SizedBox(width: 8),
                      Text(s.t('today', 'النهاردة'),
                          style: const TextStyle(fontSize: 11, color: Color(0xFF6E778C))),
                    ],
                  ]),
                ),
                ...rows.map((c) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Panel(
                        pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(children: [
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(c.start, style: const TextStyle(fontWeight: FontWeight.w900)),
                            Text(c.end,
                                style: const TextStyle(fontSize: 11, color: Color(0xFF6E778C))),
                          ]),
                          const SizedBox(width: 14),
                          Container(width: 2, height: 30, color: _accent.withOpacity(0.4)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(c.subject, style: const TextStyle(fontWeight: FontWeight.w700)),
                              if (c.room.isNotEmpty)
                                Text(c.room,
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF6E778C))),
                            ]),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFF6E778C)),
                            onPressed: () {
                              setState(() => list.remove(c));
                              _save();
                            },
                          ),
                        ]),
                      ),
                    )),
              ]),
            );
          }),
        ],
      ),
    );
  }
}
