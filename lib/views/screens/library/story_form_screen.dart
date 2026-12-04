import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/models/story.dart';
import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/library_viewmodel.dart';
import 'package:my_personal_app/viewmodels/story_form_viewmodel.dart';
import 'package:my_personal_app/views/screens/auth/auth_widgets.dart';
import 'package:my_personal_app/views/widgets/common.dart';

/// Add story (existing == null) or Edit story.
class StoryFormScreen extends StatelessWidget {
  final Story? existing;
  const StoryFormScreen({super.key, this.existing});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StoryFormViewModel(existing: existing),
      child: const _StoryFormView(),
    );
  }
}

class _StoryFormView extends StatefulWidget {
  const _StoryFormView();

  @override
  State<_StoryFormView> createState() => _StoryFormViewState();
}

class _StoryFormViewState extends State<_StoryFormView> {
  late final StoryFormViewModel vm = context.read<StoryFormViewModel>();
  late final _link = TextEditingController(text: vm.link);
  late final _title = TextEditingController(text: vm.title);
  late final _author = TextEditingController(text: vm.author);
  late final _read = TextEditingController(text: vm.read == 0 ? '' : '${vm.read}');
  late final _total =
      TextEditingController(text: vm.total == null ? '' : '${vm.total}');
  late final _notes = TextEditingController(text: vm.notes);
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    for (final c in [_link, _title, _author, _read, _total, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) {
      if (mounted) showSnack(context, 'Nothing to paste. Copy the link first.');
      return;
    }
    _link.text = text;
    vm.update(() => vm.link = text);
    _fetchDetails();
  }

  /// Wait a moment after typing stops, then look up the story.
  void _onLinkChanged(String v) {
    vm.update(() => vm.link = v);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 800), _fetchDetails);
  }

  /// Auto-fills title, author, chapters and genres from the link.
  Future<void> _fetchDetails({bool force = false}) async {
    _debounce?.cancel();
    final changed = await vm.autofill(force: force);
    if (!mounted || !changed) return;
    _title.text = vm.title;
    _author.text = vm.author;
    _total.text = vm.total == null ? '' : '${vm.total}';
  }

  Future<void> _save() async {
    final ok = await vm.save();
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      showSuccess(context,
          vm.isEdit ? 'Story successfully updated!' : 'Story successfully added to your nest!');
    } else if (vm.error != null) {
      showError(context, vm.error!);
    }
  }

  Future<void> _delete() async {
    final yes = await confirmDialog(
      context,
      title: 'Delete this story?',
      body:
          'Your progress, rating and notes for this story will be removed. This can\'t be undone.',
      confirmLabel: 'Delete story',
      cancelLabel: 'Keep it',
      danger: true,
    );
    if (!yes || !mounted) return;
    final lib = context.read<LibraryViewModel>();
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final err = await lib.deleteStory(vm.original!.id);
    if (err != null) {
      if (mounted) showError(context, err);
      return;
    }
    nav.popUntil((r) => r.isFirst);
    showNotice(messenger, 'Story successfully deleted.', kind: Notice.success);
  }

  Widget _chips<T>({
    required List<T> values,
    required String Function(T) label,
    required bool Function(T) selected,
    required void Function(T) onTap,
  }) {
    final c = context.c;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final v in values)
          ChoiceChip(
            label: Text(label(v)),
            selected: selected(v),
            onSelected: (_) => onTap(v),
            showCheckmark: false,
            selectedColor: BN.plum,
            backgroundColor: c.card,
            side: BorderSide(color: selected(v) ? BN.plum : c.border),
            shape: const StadiumBorder(),
            labelStyle: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected(v) ? Colors.white : c.text),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final vm = context.watch<StoryFormViewModel>();
    final check = vm.linkCheck;
    final blocker = vm.blocker;

    return Scaffold(
      appBar: AppBar(
        title: Text(vm.isEdit ? 'Edit story' : 'Add a story'),
        leading: IconButton(
          tooltip: 'Close without saving',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            const FieldLabel('Where do you read it?'),
            _chips<StorySource>(
              values: StorySource.values,
              label: (s) => s.label,
              selected: (s) => vm.source == s,
              onTap: (s) => vm.update(() => vm.source = s),
            ),
            const SizedBox(height: 18),
            FieldLabel(vm.source.needsLink ? 'Story link *' : 'Story link (optional)'),
            TextField(
              controller: _link,
              keyboardType: TextInputType.url,
              onChanged: _onLinkChanged,
              decoration: InputDecoration(
                hintText: 'https://www.wattpad.com/story/…',
                suffixIcon: TextButton(
                    onPressed: _paste, child: const Text('Paste')),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              check.message,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: check.isError
                    ? BN.danger
                    : (check.ok && vm.link.trim().isNotEmpty
                        ? const Color(0xFF2F7D4F)
                        : c.sub),
              ),
            ),
            if (vm.lookingUp)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                    const SizedBox(width: 10),
                    Text('Getting the story details…',
                        style: TextStyle(fontSize: 13, color: c.sub)),
                  ],
                ),
              )
            else if (vm.lookupMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                        vm.lookupFailed
                            ? Icons.info_outline_rounded
                            : Icons.auto_awesome_rounded,
                        size: 18,
                        color: vm.lookupFailed ? c.sub : BN.amber),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(vm.lookupMessage!,
                          style: TextStyle(fontSize: 13, color: c.sub)),
                    ),
                  ],
                ),
              ),
            if (!vm.lookingUp && vm.link.trim().isNotEmpty && check.ok)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _fetchDetails(force: true),
                  icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                  label: Text(vm.lookupFailed
                      ? 'Try again'
                      : 'Fill in details from link'),
                ),
              ),
            const SizedBox(height: 18),
            const FieldLabel('Title *'),
            TextField(
              controller: _title,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (v) => vm.update(() => vm.title = v),
              decoration:
                  const InputDecoration(hintText: 'e.g. Ulan sa Session Road', counterText: ''),
            ),
            const SizedBox(height: 16),
            const FieldLabel('Author or writer'),
            TextField(
              controller: _author,
              maxLength: 80,
              onChanged: (v) => vm.update(() => vm.author = v),
              decoration: const InputDecoration(
                  hintText: 'e.g. @ambonwriter', counterText: ''),
            ),
            const SizedBox(height: 16),
            const FieldLabel('Status'),
            _chips<StoryStatus>(
              values: StoryStatus.values,
              label: (s) => s.label,
              selected: (s) => vm.status == s,
              onTap: (s) => vm.update(() => vm.status = s),
            ),
            if (vm.showChapters) ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel('Chapter I\'m on'),
                        TextField(
                          controller: _read,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          onChanged: (v) =>
                              vm.update(() => vm.read = int.tryParse(v) ?? 0),
                          decoration: const InputDecoration(hintText: '0'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel('Total chapters'),
                        TextField(
                          controller: _total,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          onChanged: (v) {
                            final n = int.tryParse(v);
                            vm.update(() => vm.total = (n == null || n == 0) ? null : n);
                          },
                          decoration: const InputDecoration(hintText: 'Optional'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (vm.chaptersBad)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text('Your chapter can\'t be higher than the total.',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: BN.danger)),
                ),
            ],
            if (vm.showRating) ...[
              const SizedBox(height: 18),
              const FieldLabel('My rating'),
              StarRow(
                rating: vm.rating,
                size: 30,
                onChanged: (r) => vm.update(() => vm.rating = r),
              ),
            ],
            const SizedBox(height: 18),
            FieldLabel('Genres (pick up to ${StoryFormViewModel.maxGenres})'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final g in kGenres)
                  FilterChip(
                    label: Text(g),
                    selected: vm.genres.contains(g),
                    onSelected: vm.genres.contains(g) ||
                            vm.genres.length < StoryFormViewModel.maxGenres
                        ? (_) => vm.toggleGenre(g)
                        : null,
                    showCheckmark: false,
                    selectedColor: c.tint,
                    backgroundColor: c.card,
                    side: BorderSide(
                        color: vm.genres.contains(g) ? BN.plum : c.border),
                    shape: const StadiumBorder(),
                    labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: vm.genres.contains(g) ? c.accent : c.text),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            if (vm.coverUrl.isNotEmpty) ...[
              const FieldLabel('Cover'),
              Row(
                children: [
                  BookCover(
                      title: vm.title,
                      color: Color(vm.color),
                      imageUrl: vm.coverUrl,
                      width: 64,
                      height: 90),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Cover from the story page.',
                            style: TextStyle(fontSize: 13, color: c.sub)),
                        TextButton(
                          onPressed: () => vm.update(() => vm.coverUrl = ''),
                          style: TextButton.styleFrom(
                              foregroundColor: BN.danger,
                              padding: EdgeInsets.zero),
                          child: const Text('Remove cover image'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
            ],
            FieldLabel(vm.coverUrl.isEmpty
                ? 'Cover color'
                : 'Cover color (used if the image can\'t load)'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final col in kCoverColors)
                  Semantics(
                    button: true,
                    selected: vm.color == col.toARGB32(),
                    label: 'Cover color',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => vm.update(() => vm.color = col.toARGB32()),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: col,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: vm.color == col.toARGB32()
                                ? BN.amber
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: vm.color == col.toARGB32()
                            ? const Icon(Icons.check_rounded, color: Colors.white)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            const FieldLabel('My notes'),
            TextField(
              controller: _notes,
              maxLines: 4,
              maxLength: 500,
              onChanged: (v) => vm.update(() => vm.notes = v),
              decoration: const InputDecoration(
                  hintText: 'Favorite lines, characters, things to remember…'),
            ),
            Text('Only you can see your notes.',
                style: TextStyle(fontSize: 12, color: c.sub)),
            const SizedBox(height: 24),
            if (blocker != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(blocker,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: c.sub)),
              ),
            FilledButton(
              onPressed: blocker == null && !vm.saving ? _save : null,
              child: vm.saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white))
                  : Text(vm.isEdit ? 'Save changes' : 'Add to my nest'),
            ),
            if (vm.isEdit) ...[
              const SizedBox(height: 10),
              TextButton(
                onPressed: _delete,
                style: TextButton.styleFrom(foregroundColor: BN.danger),
                child: const Text('Delete this story'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
