import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floradex_3001/providers/auth_provider.dart';
import 'package:floradex_3001/providers/profile_provider.dart';
import 'package:floradex_3001/providers/favorite_provider.dart';

import 'package:floradex_3001/pages/favorite_page.dart';
import 'package:floradex_3001/pages/catatan_page.dart';
import 'package:floradex_3001/pages/settings_page.dart';
import 'package:floradex_3001/pages/profile_page.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _openPage(BuildContext context, Widget page) {
    Navigator.pop(context);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => page,
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar'),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari FloraDex?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm == true && context.mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final favorite = context.watch<FavoriteProvider>();

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // Profil pengguna.
            UserAccountsDrawerHeader(
              accountName: Text(profile.displayName),
              accountEmail: Text(profile.email),
              currentAccountPicture: CircleAvatar(
                backgroundColor: profile.avatarColor,
                child: Text(
                  profile.initial,
                  style: const TextStyle(
                    fontSize: 25,
                    color: Colors.white,
                  ),
                ),
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              onDetailsPressed: () {
                _openPage(context, const ProfilePage());
              },
            ),

            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Beranda'),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: const Icon(Icons.favorite_outline),
              title: const Text('Disukai'),
              trailing: favorite.jumlahFavorit > 0
                  ? CircleAvatar(
                      radius: 13,
                      backgroundColor:
                          Theme.of(context).colorScheme.primary,
                      child: Text(
                        '${favorite.jumlahFavorit}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    )
                  : const Text('0'),
              onTap: () {
                _openPage(context, const FavoritePage());
              },
            ),

            ListTile(
              leading: const Icon(Icons.edit_note),
              title: const Text('Catatan Saya'),
              onTap: () {
                _openPage(context, const CatatanPage());
              },
            ),

            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Pengaturan'),
              onTap: () {
                _openPage(context, const SettingsPage());
              },
            ),

            const Spacer(),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Profil Pengguna'),
              onTap: () {
                _openPage(context, const ProfilePage());
              },
            ),

            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () => _logout(context),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}