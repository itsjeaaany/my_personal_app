import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/models/story.dart';
import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/library_viewmodel.dart';
import 'package:my_personal_app/viewmodels/profile_viewmodel.dart';
import 'package:my_personal_app/viewmodels/search_viewmodel.dart';
import 'package:my_personal_app/views/screens/library/story_form_screen.dart';
import 'package:my_personal_app/views/widgets/common.dart';
import 'package:my_personal_app/views/widgets/story_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _filters(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<SearchViewModel>(),
        child: const _FilterSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final vm = context.watch<SearchViewModel>();
    final lib = context.watch<LibraryViewModel>();
    final buddy = context.watch<ProfileViewModel>().buddy;
    final results = vm.results(lib.stories);

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _q,
                    onChanged: vm.setQuery,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search titles, authors, genres',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: vm.query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _q.clear();
                                vm.setQuery('');
                              },
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Badge(
                  isLabelVisible: vm.filterCount > 0,
                  label: Text('${vm.filterCount}'),
                  child: IconButton.outlined(
                    tooltip: 'Filters',
                    style: IconButton.styleFrom(
                        minimumSize: const Size(52, 52),
                        side: BorderSide(color: c.border, width: 1.5)),
                    onPressed: () => _filters(context),
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
          ),
          if (vm.hasFilters)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  for (final s in vm.statuses)
                    _ActiveChip(s.label, () => vm.toggleStatus(s)),
                  for (final s in vm.sources)
                    _ActiveChip(s.label, () => vm.toggleSource(s)),
                  for (final g in vm.genres)
                    _ActiveChip(g, () => vm.toggleGenre(g)),
                  TextButton(
                      onPressed: vm.clearFilters,
                      child: const Text('Clear all')),
                ],
              ),
            ),
          Expanded(
            child: vm.isIdle
                ? ListView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    children: [
                      const SmallLabel('Browse by genre'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final g in kGenres)
                            ActionChip(
                              label: Text(g),
                              backgroundColor: c.card,
                              side: BorderSide(color: c.border),
                              shape: const StadiumBorder(),
                              labelStyle:
                                  const TextStyle(fontWeight: FontWeight.w700),
                              onPressed: () => vm.toggleGenre(g),
                            ),
                        ],
                      ),
                    ],
                  )
                : results.isEmpty
                    ? SingleChildScrollView(
                        child: EmptyState(
                          buddy: buddy,
                          title: 'No stories found',
                          body:
                              'Check the spelling, remove a filter, or add it as a new story.',
                          actionLabel: 'Add a story',
                          onAction: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const StoryFormScreen())),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                        itemCount: results.length + 1,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => i == 0
                            ? Text(
                                '${results.length} ${results.length == 1 ? 'story' : 'stories'}',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: c.sub))
                            : StoryTile(story: results[i - 1]),
                      ),
          ),
        ],
      ),
    );
  }
}

class _ActiveChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;
  const _ActiveChip(this.label, this.onRemove);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InputChip(
        label: Text(label),
        onDeleted: onRemove,
        deleteButtonTooltipMessage: 'Remove filter $label',
        backgroundColor: context.c.tint,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle:
            TextStyle(fontWeight: FontWeight.w700, color: context.c.accent),
      ),
    );
  }
}

class _FilterSheet extends StatelessWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SearchViewModel>();
    final c = context.c;

    Widget chip(String label, bool on, VoidCallback onTap) => FilterChip(
          label: Text(label),
          selected: on,
          onSelected: (_) => onTap(),
          showCheckmark: false,
          selectedColor: BN.plum,
          backgroundColor: c.card,
          side: BorderSide(color: on ? BN.plum : c.border),
          shape: const StadiumBorder(),
          labelStyle: TextStyle(
              fontWeight: FontWeight.w700, color: on ? Colors.white : c.text),
        );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Filters',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                ),
                TextButton(onPressed: vm.clearFilters, child: const Text('Reset')),
              ],
            ),
            const SizedBox(height: 12),
            const SmallLabel('Status'),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final s in StoryStatus.values)
                chip(s.label, vm.statuses.contains(s), () => vm.toggleStatus(s)),
            ]),
            const SizedBox(height: 16),
            const SmallLabel('Where I read it'),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final s in StorySource.values)
                chip(s.label, vm.sources.contains(s), () => vm.toggleSource(s)),
            ]),
            const SizedBox(height: 16),
            const SmallLabel('Genre'),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final g in kGenres)
                chip(g, vm.genres.contains(g), () => vm.toggleGenre(g)),
            ]),
            const SizedBox(height: 24),
            FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Show results')),
          ],
        ),
      ),
    );
  }
}
