import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/models/report.dart';
import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/admin_viewmodel.dart';
import 'package:my_personal_app/views/screens/auth/auth_widgets.dart';
import 'package:my_personal_app/views/widgets/common.dart';
import 'admin_shell.dart';

/// Full report: who sent it, the message, and controls to change the
/// status and reply to the reader. The reader sees both in My reports.
class AdminReportDetailScreen extends StatefulWidget {
  /// Firestore path of the report (Report.path).
  final String reportId;
  const AdminReportDetailScreen({super.key, required this.reportId});

  @override
  State<AdminReportDetailScreen> createState() =>
      _AdminReportDetailScreenState();
}

class _AdminReportDetailScreenState extends State<AdminReportDetailScreen> {
  final _reply = TextEditingController();
  String? _status;
  bool _loaded = false;

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Report? _find(AdminViewModel vm) {
    for (final r in vm.reports) {
      if (r.path == widget.reportId) return r;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final vm = context.watch<AdminViewModel>();
    final r = _find(vm);
    if (r == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('This report was deleted.')));
    }
    if (!_loaded) {
      _loaded = true;
      _status = r.status;
      _reply.text = r.adminReply;
    }
    final changed = _status != r.status || _reply.text.trim() != r.adminReply;

    Widget info(String label, String value, {bool copy = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                  width: 96,
                  child: Text(label,
                      style: TextStyle(fontSize: 13, color: c.sub))),
              Expanded(
                  child: Text(value.isEmpty ? '—' : value,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600))),
              if (copy && value.isNotEmpty)
                InkWell(
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: value));
                    if (context.mounted) showSuccess(context, 'Copied!');
                  },
                  child: Icon(Icons.copy_rounded, size: 18, color: c.sub),
                ),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(r.isProblem ? 'Problem report' : 'Feedback')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(r.category,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                ),
                ReportStatusChip(report: r),
              ],
            ),
            const SizedBox(height: 12),
            CardBox(
              child: Text(r.message,
                  style: const TextStyle(fontSize: 15, height: 1.5)),
            ),
            const SizedBox(height: 16),
            const SmallLabel('Sent by'),
            const SizedBox(height: 6),
            CardBox(
              child: Column(
                children: [
                  info('Name', r.userName),
                  info('Email', r.userEmail, copy: true),
                  info('User ID', r.userId, copy: true),
                  info('Sent', '${formatDate(r.createdAt)} (${timeAgo(r.createdAt)})'),
                  info('App version', r.appVersion),
                  if (r.updatedAt != null)
                    info('Last update', timeAgo(r.updatedAt)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const FieldLabel('Status'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in Report.statuses)
                  ChoiceChip(
                    label: Text(Report.labelFor(s, problem: r.isProblem)),
                    selected: _status == s,
                    onSelected: (_) => setState(() => _status = s),
                    showCheckmark: false,
                    selectedColor: BN.plum,
                    backgroundColor: c.card,
                    side: BorderSide(color: _status == s ? BN.plum : c.border),
                    shape: const StadiumBorder(),
                    labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _status == s ? Colors.white : c.text),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            const FieldLabel('Reply to the reader (optional)'),
            TextField(
              controller: _reply,
              maxLines: 4,
              maxLength: 500,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: r.isProblem
                    ? 'e.g. Thanks! We fixed the link problem in the latest update.'
                    : 'e.g. Thank you for the idea! We added it to our plans.',
              ),
            ),
            Text('The reader sees this in Profile › My reports.',
                style: TextStyle(fontSize: 12, color: c.sub)),
            const SizedBox(height: 20),
            BusyButton(
              label: 'Save changes',
              onPressed: !changed
                  ? null
                  : () async {
                      final err = await vm.updateReport(r,
                          status: _status!, reply: _reply.text);
                      if (!context.mounted) return;
                      if (err != null) {
                        showError(context, err);
                      } else {
                        showSuccess(context, 'Report successfully updated!');
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }
}
