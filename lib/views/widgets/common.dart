import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:my_personal_app/models/story.dart';
import 'package:my_personal_app/theme/app_colors.dart';
import 'buddy.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String formatDate(DateTime? d) {
  if (d == null) return 'Just now';
  return '${_months[d.month - 1]} ${d.day}, ${d.year}';
}

String timeAgo(DateTime? d) {
  if (d == null) return 'just now';
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes} min ago';
  if (diff.inDays < 1) return '${diff.inHours} hr ago';
  if (diff.inDays == 1) return 'yesterday';
  if (diff.inDays < 7) return '${diff.inDays} days ago';
  return formatDate(d);
}

/// Kind of pop-up message at the bottom of the screen.
enum Notice { info, success, error }

/// Shows a short message. Use [showSuccess] after add / edit / delete
/// and [showError] when something failed.
void showSnack(BuildContext context, String text,
    {String? actionLabel, VoidCallback? onAction, Notice kind = Notice.info}) {
  showNotice(ScaffoldMessenger.of(context), text,
      actionLabel: actionLabel, onAction: onAction, kind: kind);
}

void showSuccess(BuildContext context, String text,
        {String? actionLabel, VoidCallback? onAction}) =>
    showSnack(context, text,
        actionLabel: actionLabel, onAction: onAction, kind: Notice.success);

void showError(BuildContext context, String text) =>
    showSnack(context, text, kind: Notice.error);

/// Same as [showSnack], but works after the screen was closed
/// (grab the messenger before Navigator.pop).
void showNotice(ScaffoldMessengerState m, String text,
    {String? actionLabel, VoidCallback? onAction, Notice kind = Notice.info}) {
  final (IconData? icon, Color? bg) = switch (kind) {
    Notice.success => (Icons.check_circle_rounded, const Color(0xFF2F7D4F)),
    Notice.error => (Icons.error_rounded, BN.danger),
    Notice.info => (null, null),
  };
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    backgroundColor: bg,
    duration: Duration(seconds: kind == Notice.error ? 4 : 3),
    content: Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Text(text,
              style: bg == null
                  ? null
                  : const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
        ),
      ],
    ),
    action: actionLabel == null
        ? null
        : SnackBarAction(
            label: actionLabel,
            textColor: bg == null ? null : Colors.white,
            onPressed: onAction ?? () {}),
  ));
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool danger = false,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      content: Text(body),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(cancelLabel)),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            backgroundColor: danger ? BN.danger : BN.plum,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// White rounded card with a thin border.
class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;
  final Color? color;
  const CardBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.radius = 20,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Material(
      color: color ?? c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: color == null ? c.border : Colors.transparent),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(text,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
        ?trailing,
      ],
    );
  }
}

/// Small grey label like "ACCOUNT".
class SmallLabel extends StatelessWidget {
  final String text;
  const SmallLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        color: context.c.sub,
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final StoryStatus status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: status.chipBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: TextStyle(
            fontSize: 11, fontWeight: FontWeight.w700, color: status.chipText),
      ),
    );
  }
}

/// Book cover: the story's cover image when there is one,
/// otherwise a colored cover with the title printed on it.
class BookCover extends StatelessWidget {
  final String title;
  final Color color;
  final double width;
  final double height;
  final String imageUrl;
  const BookCover({
    super.key,
    required this.title,
    required this.color,
    this.width = 52,
    this.height = 72,
    this.imageUrl = '',
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) return _colored();
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width / 7),
        boxShadow: [
          BoxShadow(
            color: BN.plumDark.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(width / 7),
        child: Image.network(
          imageUrl,
          width: width,
          height: height,
          fit: BoxFit.cover,
          // No internet or the image was removed: show the colored cover.
          errorBuilder: (_, _, _) => _colored(),
          loadingBuilder: (_, child, progress) =>
              progress == null ? child : _colored(),
        ),
      ),
    );
  }

  Widget _colored() {
    final font = math.max(7.0, width / 7.5);
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(width / 10),
      alignment: Alignment.bottomLeft,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(width / 7),
        boxShadow: [
          BoxShadow(
            color: BN.plumDark.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Text(
        title.toUpperCase(),
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: font,
          height: 1.15,
          fontWeight: FontWeight.w800,
          color: BN.cream,
        ),
      ),
    );
  }
}

class ProgressLine extends StatelessWidget {
  final double value;
  final double height;
  const ProgressLine({super.key, required this.value, this.height = 6});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: c.track,
        valueColor: AlwaysStoppedAnimation(c.bar),
      ),
    );
  }
}

class StarRow extends StatelessWidget {
  final int rating;
  final double size;
  final ValueChanged<int>? onChanged;
  const StarRow(
      {super.key, required this.rating, this.size = 16, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final off = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF5E5466)
        : const Color(0xFFD9CDD6);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          onChanged == null
              ? Icon(Icons.star_rounded,
                  size: size, color: i <= rating ? BN.amber : off)
              : IconButton(
                  tooltip: '$i star${i == 1 ? '' : 's'}',
                  onPressed: () => onChanged!(i == rating ? 0 : i),
                  icon: Icon(Icons.star_rounded,
                      size: size, color: i <= rating ? BN.amber : off),
                ),
      ],
    );
  }
}

/// Friendly empty or error state with the buddy.
class EmptyState extends StatelessWidget {
  final String buddy;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyState({
    super.key,
    required this.buddy,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BuddyAvatar(id: buddy, size: 110),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(body,
              textAlign: TextAlign.center,
              style:
                  TextStyle(fontSize: 15, height: 1.5, color: context.c.sub)),
          if (actionLabel != null) ...[
            const SizedBox(height: 20),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

/// Button that shows a spinner while [onPressed] runs.
class BusyButton extends StatefulWidget {
  final String label;
  final Future<void> Function()? onPressed;
  final Color? color;
  const BusyButton(
      {super.key, required this.label, required this.onPressed, this.color});

  @override
  State<BusyButton> createState() => _BusyButtonState();
}

class _BusyButtonState extends State<BusyButton> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: widget.color == null
          ? null
          : FilledButton.styleFrom(backgroundColor: widget.color),
      onPressed: widget.onPressed == null || _busy
          ? null
          : () async {
              setState(() => _busy = true);
              try {
                await widget.onPressed!();
              } finally {
                if (mounted) setState(() => _busy = false);
              }
            },
      child: _busy
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  strokeWidth: 2.5, color: Colors.white),
            )
          : Text(widget.label),
    );
  }
}
