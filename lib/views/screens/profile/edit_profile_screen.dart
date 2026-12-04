import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/viewmodels/profile_viewmodel.dart';
import 'package:my_personal_app/views/screens/auth/auth_widgets.dart';
import 'package:my_personal_app/views/widgets/common.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final ProfileViewModel me = context.read<ProfileViewModel>();
  late final _name = TextEditingController(text: me.name);
  late final _handle = TextEditingController(text: me.profile?.handle ?? '');
  late final _city = TextEditingController(text: me.profile?.city ?? '');
  late final _bio = TextEditingController(text: me.profile?.bio ?? '');

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in [_name, _handle, _city, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _name.text.trim().length >= 2;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            const FieldLabel('Full name *'),
            TextField(
              controller: _name,
              maxLength: 60,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(counterText: ''),
            ),
            const SizedBox(height: 16),
            const FieldLabel('Username'),
            TextField(
              controller: _handle,
              maxLength: 30,
              decoration: const InputDecoration(
                  hintText: '@beareads', counterText: ''),
            ),
            const SizedBox(height: 16),
            const FieldLabel('City'),
            TextField(
              controller: _city,
              maxLength: 40,
              decoration: const InputDecoration(
                  hintText: 'Davao City', counterText: ''),
            ),
            const SizedBox(height: 16),
            const FieldLabel('Bio'),
            TextField(
              controller: _bio,
              maxLines: 3,
              maxLength: 160,
              decoration: const InputDecoration(
                  hintText: 'What do you love to read?'),
            ),
            const SizedBox(height: 24),
            BusyButton(
              label: 'Save',
              onPressed: !ready
                  ? null
                  : () async {
                      final nav = Navigator.of(context);
                      final messenger = ScaffoldMessenger.of(context);
                      final err = await me.saveProfile(
                        name: _name.text,
                        handle: _handle.text,
                        city: _city.text,
                        bio: _bio.text,
                      );
                      if (err != null) {
                        if (context.mounted) showError(context, err);
                        return;
                      }
                      nav.pop();
                      showNotice(messenger, 'Profile successfully updated!', kind: Notice.success);
                    },
            ),
          ],
        ),
      ),
    );
  }
}
