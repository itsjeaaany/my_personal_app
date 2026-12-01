import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:my_personal_app/models/story.dart';
import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/library_viewmodel.dart';
import 'package:my_personal_app/viewmodels/settings_viewmodel.dart';
import 'package:my_personal_app/views/screens/library/story_form_screen.dart';
import 'common.dart';

/// Amber "Continue on Wattpad" button.
class ContinueButton extends StatelessWidget {
  final Story story;
  const ContinueButton({super.key, required this.story});

  @override
  Widget build(BuildContext context) {
    final where = story.source == StorySource.wattpad ? 'Wattpad' : 'the web';
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: BN.amber,
        foregroundColor: BN.plumDark,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
      ),
      onPressed: () => openStoryLink(context, story),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Continue on $where'),
          const SizedBox(width: 8),
          const Icon(Icons.open_in_new_rounded, size: 18),
        ],
      ),
    );
  }
}

/// Opens the story link in Wattpad or the browser, then asks for progress.
Future<void> openStoryLink(BuildContext context, Story story) async {
  final uri = Uri.tryParse(story.link.trim());
  final settings = context.read<SettingsViewModel>();

  if (uri == null || uri.host.isEmpty) {
    await _linkBroken(context, story);
    return;
  }

  if (settings.confirmLinks) {
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
            story.source == StorySource.wattpad ? 'Open in Wattpad?' : 'Open this link?',
            style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${story.title} · ${story.chapterText}'),
            const SizedBox(height: 12),
            Text(uri.host,
                style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(
              uri.scheme == 'https' ? 'Secure link (https)' : 'Not a secure link (http)',
              style: TextStyle(fontSize: 13, color: ctx.c.sub),
            ),
            const SizedBox(height: 12),
            Text(
              'The Wattpad app opens if it is installed. If not, the story opens in your browser.',
              style: TextStyle(fontSize: 13, color: ctx.c.sub),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Open'),
          ),
        ],
      ),
    );
    if (go != true) return;
  }

  bool opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!context.mounted) return;
  if (!opened) {
    await _linkBroken(context, story);
    return;
  }

  // Shown when the user comes back to BookNest.
  if (story.status == StoryStatus.reading || story.status == StoryStatus.toread) {
    await showProgressSheet(context, story);
  }
}

Future<void> _linkBroken(BuildContext context, Story story) async {
  final edit = await confirmDialog(
    context,
    title: 'Link not working',
    body:
        'We couldn\'t open this link. It may be wrong, or the story was removed. You can paste a new link.',
    confirmLabel: 'Fix the link',
  );
  if (edit && context.mounted) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => StoryFormScreen(existing: story)));
  }
}

/// "Welcome back! What chapter are you on now?"
Future<void> showProgressSheet(BuildContext context, Story story) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ProgressSheet(story: story),
  );
}

class _ProgressSheet extends StatefulWidget {
  final Story story;
  const _ProgressSheet({required this.story});

  @override
  State<_ProgressSheet> createState() => _ProgressSheetState();
}

class _ProgressSheetState extends State<_ProgressSheet> {
  late int _ch = widget.story.read;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = widget.story;
    final gained = _ch - s.read;
    final max = s.total ?? 9999;

    Widget step(IconData icon, String tip, VoidCallback? onTap) => IconButton.filledTonal(
          tooltip: tip,
          iconSize: 28,
          style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
          onPressed: onTap,
          icon: Icon(icon),
        );

    return Padding(
      padding: EdgeInsets.fromLTRB(
          24, 0, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Update your progress',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(s.title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: c.sub)),
          const SizedBox(height: 20),
          const Center(child: SmallLabel('I\'m now on')),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              step(Icons.remove_rounded, 'One chapter back',
                  _ch > 0 ? () => setState(() => _ch--) : null),
              SizedBox(
                width: 120,
                child: Text('$_ch',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 44, fontWeight: FontWeight.w800)),
              ),
              step(Icons.add_rounded, 'One chapter forward',
                  _ch < max ? () => setState(() => _ch++) : null),
            ],
          ),
          Text(
            s.total != null ? 'chapter of ${s.total}' : 'chapter',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: c.sub),
          ),
          const SizedBox(height: 8),
          Text(
            gained > 0
                ? '+$gained chapter${gained == 1 ? '' : 's'} today. Nice!'
                : ' ',
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF2F7D4F)),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: gained == 0
                ? null
                : () async {
                    final lib = context.read<LibraryViewModel>();
                    final nav = Navigator.of(context);
                    final err = await lib.setProgress(s, _ch);
                    nav.pop();
                    if (err != null && context.mounted) showSnack(context, err);
                  },
            child: const Text('Save progress'),
          ),
          const SizedBox(height: 8),
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('I didn\'t read this time')),
        ],
      ),
    );
  }
}
