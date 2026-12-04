import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/models/report.dart';
import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/admin_viewmodel.dart';
import 'package:my_personal_app/viewmodels/auth_viewmodel.dart';
import 'package:my_personal_app/views/widgets/common.dart';
import 'admin_report_detail_screen.dart';
import 'admin_reports_screen.dart';

/// Home of the Developer / Admin account.
/// Tabs: Dashboard, Reports (problems), Feedback.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tab = 0;

  Future<void> _logOut() async {
    final yes = await confirmDialog(
      context,
      title: 'Log out?',
      body: 'You will go back to the welcome screen.',
      confirmLabel: 'Log out',
    );
    if (!yes || !mounted) return;
    await context.read<AuthViewModel>().logOut();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    const titles = ['Admin dashboard', 'Problem reports', 'Reader feedback'];
    final newProblems = vm.countProblems('received');

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_tab]),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: _logOut,
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          _Dashboard(onOpenTab: (i) => setState(() => _tab = i)),
          const AdminReportsScreen(type: 'problem'),
          const AdminReportsScreen(type: 'feedback'),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard'),
          NavigationDestination(
              icon: Badge(
                isLabelVisible: newProblems > 0,
                label: Text('$newProblems'),
                child: const Icon(Icons.bug_report_outlined),
              ),
              selectedIcon: const Icon(Icons.bug_report_rounded),
              label: 'Reports'),
          NavigationDestination(
              icon: Badge(
                isLabelVisible: vm.newFeedback > 0,
                label: Text('${vm.newFeedback}'),
                child: const Icon(Icons.chat_bubble_outline_rounded),
              ),
              selectedIcon: const Icon(Icons.chat_bubble_rounded),
              label: 'Feedback'),
        ],
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  final ValueChanged<int> onOpenTab;
  const _Dashboard({required this.onOpenTab});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final vm = context.watch<AdminViewModel>();
    if (vm.loading) return const LoadingView();
    if (vm.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(vm.error!, textAlign: TextAlign.center),
        ),
      );
    }
    final latest = vm.reports.take(5).toList();

    return RefreshIndicator(
      onRefresh: vm.refreshReaders,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          Text('Here is what readers are telling you.',
              style: TextStyle(fontSize: 15, color: c.sub)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _Stat(
                  label: 'New reports',
                  value: '${vm.countProblems('received')}',
                  icon: Icons.mark_email_unread_rounded,
                  color: BN.danger,
                  onTap: () => onOpenTab(1)),
              _Stat(
                  label: 'In review',
                  value: '${vm.countProblems('in_progress')}',
                  icon: Icons.hourglass_top_rounded,
                  color: BN.amberDark,
                  onTap: () => onOpenTab(1)),
              _Stat(
                  label: 'Fixed',
                  value: '${vm.countProblems('fixed')}',
                  icon: Icons.check_circle_rounded,
                  color: BN.success,
                  onTap: () => onOpenTab(1)),
              _Stat(
                  label: 'New feedback',
                  value: '${vm.newFeedback}',
                  icon: Icons.chat_bubble_rounded,
                  color: BN.plum,
                  onTap: () => onOpenTab(2)),
              _Stat(
                  label: 'Readers',
                  value: vm.readers == null ? '–' : '${vm.readers}',
                  icon: Icons.people_alt_rounded,
                  color: const Color(0xFF3B5B8C)),
              _Stat(
                  label: 'Sent this week',
                  value: '${vm.thisWeek}',
                  icon: Icons.calendar_today_rounded,
                  color: const Color(0xFF2F5D50)),
            ],
          ),
          const SizedBox(height: 24),
          const SectionTitle('Most reported problems'),
          const SizedBox(height: 10),
          if (vm.topCategories.isEmpty)
            Text('No problem reports yet.', style: TextStyle(color: c.sub))
          else
            CardBox(
              child: Column(
                children: [
                  for (final e in vm.topCategories)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                  child: Text(e.key,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700))),
                              Text('${e.value}',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: c.accent)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ProgressLine(
                              value: e.value /
                                  vm.topCategories.first.value.toDouble()),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          const SectionTitle('Latest messages'),
          const SizedBox(height: 10),
          if (latest.isEmpty)
            Text('Nothing yet. Reports and feedback will show up here.',
                style: TextStyle(color: c.sub))
          else
            for (final r in latest)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AdminReportTile(report: r),
              ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _Stat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CardBox(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 22),
          Text(value,
              style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w800, color: color)),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: context.c.sub)),
        ],
      ),
    );
  }
}

/// One report in a list. Tap to open the details.
class AdminReportTile extends StatelessWidget {
  final Report report;
  const AdminReportTile({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final r = report;
    return CardBox(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(
                    value: context.read<AdminViewModel>(),
                    child: AdminReportDetailScreen(reportId: r.path),
                  ))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                  r.isProblem
                      ? Icons.bug_report_rounded
                      : Icons.chat_bubble_rounded,
                  size: 18,
                  color: r.isProblem ? BN.danger : BN.plum),
              const SizedBox(width: 8),
              Expanded(
                child: Text(r.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
              ),
              ReportStatusChip(report: r),
            ],
          ),
          const SizedBox(height: 6),
          Text(r.message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, height: 1.4)),
          const SizedBox(height: 6),
          Text(
              '${r.userName.isEmpty ? 'Reader' : r.userName} · ${timeAgo(r.createdAt)}',
              style: TextStyle(fontSize: 12, color: c.sub)),
        ],
      ),
    );
  }
}

class ReportStatusChip extends StatelessWidget {
  final Report report;
  const ReportStatusChip({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (report.status) {
      'fixed' => (BN.successBg, BN.success),
      'in_progress' => (const Color(0xFFFCEFD9), const Color(0xFF7A4A0C)),
      _ => (BN.dangerBg, BN.danger),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(report.statusLabel,
          style:
              TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}
