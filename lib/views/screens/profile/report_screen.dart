import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/models/report.dart';
import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/profile_viewmodel.dart';
import 'package:my_personal_app/views/screens/auth/auth_widgets.dart';
import 'package:my_personal_app/views/widgets/buddy.dart';
import 'package:my_personal_app/views/widgets/common.dart';

/// "Report a problem" (type: problem) or "Send feedback" (type: feedback).
class ReportScreen extends StatefulWidget {
  final String type;
  const ReportScreen({super.key, required this.type});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _msg = TextEditingController();
  String? _category;

  bool get _isProblem => widget.type == 'problem';

  List<String> get _categories => _isProblem
      ? const [
          'Link won\'t open',
          'Can\'t log in',
          'Missing stories',
          'App is slow or crashes',
          'Something else',
        ]
      : const [
          'I have an idea',
          'Something I like',
          'Something is confusing',
          'Something else',
        ];

  @override
  void initState() {
    super.initState();
    _msg.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _msg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final me = context.read<ProfileViewModel>();
    final ready = _category != null && _msg.text.trim().length >= 10;

    return Scaffold(
      appBar: AppBar(
          title: Text(_isProblem ? 'Report a problem' : 'Send feedback')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            BuddySays(
              buddy: me.buddy,
              text: _isProblem
                  ? 'Oh no! Tell me what happened and we\'ll look into it.'
                  : 'I love hearing from you! What\'s on your mind?',
            ),
            const SizedBox(height: 20),
            FieldLabel(_isProblem ? 'What went wrong?' : 'What kind of feedback?'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final cat in _categories)
                  ChoiceChip(
                    label: Text(cat),
                    selected: _category == cat,
                    onSelected: (_) => setState(() => _category = cat),
                    showCheckmark: false,
                    selectedColor: BN.plum,
                    backgroundColor: c.card,
                    side: BorderSide(
                        color: _category == cat ? BN.plum : c.border),
                    shape: const StadiumBorder(),
                    labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _category == cat ? Colors.white : c.text),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            FieldLabel(_isProblem ? 'Tell us more' : 'Your message'),
            TextField(
              controller: _msg,
              maxLines: 6,
              maxLength: 1000,
              decoration: InputDecoration(
                hintText: _isProblem
                    ? 'What were you doing when it happened? Which story?'
                    : 'Write anything. At least 10 characters.',
              ),
            ),
            const SizedBox(height: 16),
            BusyButton(
              label: _isProblem ? 'Send report' : 'Send feedback',
              onPressed: !ready
                  ? null
                  : () async {
                      final nav = Navigator.of(context);
                      final messenger = ScaffoldMessenger.of(context);
                      final err = await me.sendReport(Report(
                        type: widget.type,
                        category: _category!,
                        message: _msg.text,
                      ));
                      if (err != null) {
                        if (context.mounted) showError(context, err);
                        return;
                      }
                      nav.pop();
                      showNotice(
                          messenger,
                          _isProblem
                              ? 'Report successfully sent! You can track it in My reports.'
                              : 'Feedback successfully sent. Thank you!',
                          kind: Notice.success);
                    },
            ),
          ],
        ),
      ),
    );
  }
}
