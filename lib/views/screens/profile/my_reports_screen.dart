import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/profile_viewmodel.dart';
import 'package:my_personal_app/views/screens/profile/report_screen.dart';
import 'package:my_personal_app/views/widgets/common.dart';

class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final me = context.watch<ProfileViewModel>();
    final list = me.reports;

    return Scaffold(
      appBar: AppBar(title: const Text('My reports')),
      body: list.isEmpty
          ? SingleChildScrollView(
              child: EmptyState(
                buddy: me.buddy,
                title: 'No reports yet',
                body: 'Problems and feedback you send will show up here.',
                actionLabel: 'Report a problem',
                onAction: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ReportScreen(type: 'problem'))),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final r = list[i];
                final fixed = r.status == 'fixed';
                return CardBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(r.category,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w800)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: fixed ? BN.successBg : const Color(0xFFFCEFD9),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(r.statusLabel,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: fixed
                                        ? BN.success
                                        : const Color(0xFF7A4A0C))),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                          '${r.type == 'problem' ? 'Problem' : 'Feedback'} · ${formatDate(r.createdAt)}',
                          style: TextStyle(fontSize: 12, color: c.sub)),
                      const SizedBox(height: 8),
                      Text(r.message,
                          style: const TextStyle(fontSize: 14, height: 1.45)),
                      if (r.adminReply.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: c.tint,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Reply from the BookNest team',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: c.accent)),
                              const SizedBox(height: 4),
                              Text(r.adminReply,
                                  style: const TextStyle(
                                      fontSize: 14, height: 1.45)),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }
}
