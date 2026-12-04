import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/models/shelf.dart';
import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/library_viewmodel.dart';
import 'package:my_personal_app/views/screens/auth/auth_widgets.dart';
import 'package:my_personal_app/views/widgets/common.dart';

/// Create a shelf, or rename / recolor one.
class ShelfFormScreen extends StatefulWidget {
  final Shelf? existing;
  const ShelfFormScreen({super.key, this.existing});

  @override
  State<ShelfFormScreen> createState() => _ShelfFormScreenState();
}

class _ShelfFormScreenState extends State<ShelfFormScreen> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _desc = TextEditingController(text: widget.existing?.desc ?? '');
  late int _color = widget.existing?.colorIndex ?? 0;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final lib = context.read<LibraryViewModel>();
    final name = _name.text.trim();
    final taken = lib.shelfNameTaken(name, exceptId: widget.existing?.id);
    final ready = name.isNotEmpty && !taken;
    final pal = kShelfColors[_color];

    return Scaffold(
      appBar: AppBar(
          title: Text(widget.existing == null ? 'New shelf' : 'Edit shelf')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Container(
              height: 110,
              decoration: BoxDecoration(
                  color: pal.tint, borderRadius: BorderRadius.circular(18)),
              alignment: Alignment.center,
              child: Text(name.isEmpty ? 'Your shelf name' : name,
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: pal.color)),
            ),
            const SizedBox(height: 20),
            const FieldLabel('Shelf name *'),
            TextField(
              controller: _name,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'e.g. Comfort reads',
                errorText:
                    taken ? 'You already have a shelf with this name.' : null,
              ),
            ),
            const SizedBox(height: 8),
            const FieldLabel('Description (optional)'),
            TextField(
              controller: _desc,
              maxLength: 120,
              maxLines: 2,
              decoration: const InputDecoration(
                  hintText: 'Stories I read when I\'m tired from school.'),
            ),
            const SizedBox(height: 8),
            const FieldLabel('Color'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < kShelfColors.length; i++)
                  Semantics(
                    button: true,
                    selected: i == _color,
                    label: kShelfColors[i].name,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => setState(() => _color = i),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: kShelfColors[i].color,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: i == _color ? BN.amber : Colors.transparent,
                              width: 3),
                        ),
                        child: i == _color
                            ? const Icon(Icons.check_rounded,
                                color: Colors.white)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Shelves are only for you. A story can be on many shelves.',
                style: TextStyle(fontSize: 13, color: c.sub)),
            const SizedBox(height: 20),
            BusyButton(
              label: widget.existing == null ? 'Create shelf' : 'Save changes',
              onPressed: !ready
                  ? null
                  : () async {
                      final nav = Navigator.of(context);
                      final messenger = ScaffoldMessenger.of(context);
                      final isNew = widget.existing == null;
                      final err = await lib.saveShelf(Shelf(
                        id: widget.existing?.id ?? '',
                        name: name,
                        desc: _desc.text,
                        colorIndex: _color,
                      ));
                      if (err != null) {
                        if (context.mounted) showError(context, err);
                        return;
                      }
                      nav.pop();
                      showNotice(
                          messenger,
                          isNew
                              ? 'Shelf successfully created!'
                              : 'Shelf successfully updated!',
                          kind: Notice.success);
                    },
            ),
          ],
        ),
      ),
    );
  }
}
