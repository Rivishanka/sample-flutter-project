import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../models/user_model.dart';

class DrawerWidget extends StatelessWidget {
  const DrawerWidget({
    super.key,
    required this.user,
    required this.onHome,
    required this.onSettings,
    required this.onAbout,
    required this.onLogout,
  });

  final UserModel? user;
  final VoidCallback onHome;
  final VoidCallback onSettings;
  final VoidCallback onAbout;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            ListTile(
              leading: CircleAvatar(
                foregroundImage: (user?.profileImageUrl ?? '').isEmpty
                    ? null
                    : NetworkImage(user!.profileImageUrl),
                child: (user?.profileImageUrl ?? '').isEmpty
                    ? const Icon(Icons.person)
                    : null,
              ),
              title: Text(user?.username ?? 'Guest'),
              subtitle: Text(user?.name ?? ''),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text(AppStrings.home),
              onTap: () {
                Navigator.of(context).pop();
                onHome();
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text(AppStrings.settings),
              onTap: () {
                Navigator.of(context).pop();
                onSettings();
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text(AppStrings.about),
              onTap: () {
                Navigator.of(context).pop();
                onAbout();
              },
            ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text(AppStrings.logout),
              onTap: () async {
                Navigator.of(context).pop();
                await onLogout();
              },
            ),
          ],
        ),
      ),
    );
  }
}

