import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/profile_viewmodel.dart';
import 'package:my_personal_app/views/widgets/buddy.dart';
import 'package:my_personal_app/views/widgets/common.dart';

class SetGoalScreen extends StatefulWidget {
  final int current;
  final int finished;
  const SetGoalScreen({super.key, required this.current, required this.finished});

  @override
  State<SetGoalScreen> createState() => _SetGoalScreenState();
}

class _SetGoalScreenState extends State<SetGoalScreen> {
  late double _goal = widget.current.clamp(1, 100).toDouble();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final me = context.read<ProfileViewModel>();
    final now = DateTime.now();
    final goal = _goal.round();
    final left = (goal - widget.finished).clamp(0, 999);
    final monthsLeft = 12 - now.month + 1;
    final pm = left / monthsLeft;

    final (String note, Color color) = left == 0
        ? ('You already reached this goal! Aim higher?', BN.success)
        : pm <= 1
            ? ('Very doable. Nice and relaxed.', BN.success)
            : pm <= 3
                ? ('A good challenge. Read a little every day.', const Color(0xFF8A5A12))
                : ('This is a lot for the time left. You can lower it anytime.', BN.danger);

    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(
                  child: Text(label,
                      style: TextStyle(fontSize: 14, color: c.sub))),
              Text(value,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800)),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text('${now.year} reading goal')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            BuddySays(buddy: me.buddy, text: note),
            const SizedBox(height: 24),
            Text('$goal',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w800)),
            Text('books this year',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: c.sub)),
            Slider(
              value: _goal,
              min: 1,
              max: 100,
              divisions: 99,
              label: '$goal',
              activeColor: BN.plum,
              onChanged: (v) => setState(() => _goal = v),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                for (final p in [12, 24, 30, 52])
                  ChoiceChip(
                    label: Text('$p'),
                    selected: goal == p,
                    onSelected: (_) => setState(() => _goal = p.toDouble()),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SmallLabel('What this means'),
                  const SizedBox(height: 6),
                  row('Already finished', '${widget.finished} books'),
                  row('Still to go', '$left books'),
                  row('Needed per month (until Dec)',
                      pm % 1 == 0 ? pm.toInt().toString() : pm.toStringAsFixed(1)),
                  const SizedBox(height: 6),
                  Text(note,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: color)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            BusyButton(
              label: 'Save goal',
              onPressed: () async {
                final nav = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                final err = await me.setGoal(goal);
                if (err != null) {
                  if (context.mounted) showError(context, err);
                  return;
                }
                nav.pop();
                showNotice(messenger, 'Reading goal successfully updated!', kind: Notice.success);
              },
            ),
          ],
        ),
      ),
    );
  }
}
