import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/models/report.dart';
import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/admin_viewmodel.dart';
import 'package:my_personal_app/views/widgets/common.dart';
import 'admin_shell.dart';

/// List of problem reports (type 'problem') or feedback (type 'feedback')
/// with a status filter and a search box.
class AdminReportsScreen extends StatefulWidget {
  final String type;
  const AdminReportsScreen({super.key, required this.type});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  String _status = 'all';
  String _query = '';

  bool get _problem => widget.type == 'problem';

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final vm = context.watch<AdminViewModel>();
    if (vm.loading) return const LoadingView();
    if (vm.error != null) {
      return Center(
          child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(vm.error!, textAlign: TextAlign.center)));
    }

    final all = _problem ? vm.problems : vm.feedback;
    final q = _query.trim().toLowerCase();
    final list = all.where((r) {
      if (_status != 'all' && r.status != _status) return false;
      if (q.isEmpty) return true;
      return '${r.category} ${r.message} ${r.userName} ${r.userEmail}'
          .toLowerCase()
          .contains(q);
    }).toList();

    int count(String s) =>
        s == 'all' ? all.length : all.where((r) => r.status == s).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            hintText: 'Search message, reader or email',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final s in ['all', ...Report.statuses])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                        '${s == 'all' ? 'All' : Report.labelFor(s, problem: _problem)} (${count(s)})'),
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
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Text(
              all.isEmpty
                  ? (_problem
                      ? 'No problem reports yet. Great news!'
                      : 'No feedback yet.')
                  : 'Nothing matches this filter.',
              textAlign: TextAlign.center,
              style: TextStyle(color: c.sub),
            ),
          )
        else
          for (final r in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AdminReportTile(report: r),
            ),
      ],
    );
  }
}
