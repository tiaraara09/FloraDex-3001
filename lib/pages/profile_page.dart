import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floradex_3001/providers/profile_provider.dart';
import 'package:floradex_3001/utils/app_colors.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: context.read<ProfileProvider>().displayName,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama tidak boleh kosong.'),
        ),
      );
      return;
    }

    await context.read<ProfileProvider>().updateName(name);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profil berhasil diperbarui.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Pengguna'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: profile.avatarColor,
              child: Text(
                profile.initial,
                style: const TextStyle(
                  fontSize: 32,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'Nama Pengguna',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Masukkan nama pengguna',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Email Login',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          // Email ditampilkan dalam kolom baca-saja.
          TextField(
            readOnly: true,
            controller: TextEditingController(text: profile.email),
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.email_outlined),
              helperText: 'Email tidak dapat diubah dari halaman ini.',
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'Warna Avatar',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: List.generate(
              AppColors.avatarColors.length,
              (index) {
                final color = AppColors.avatarColors[index];
                final selected = profile.colorIndex == index;

                return Tooltip(
                  message: AppColors.avatarNames[index],
                  child: InkWell(
                    onTap: () {
                      context
                          .read<ProfileProvider>()
                          .updateColor(index);
                    },
                    borderRadius: BorderRadius.circular(30),
                    child: CircleAvatar(
                      radius: 23,
                      backgroundColor: color,
                      child: selected
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 32),

          ElevatedButton.icon(
            onPressed: _saveName,
            icon: const Icon(Icons.save),
            label: const Text('Simpan Perubahan'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(15),
            ),
          ),
        ],
      ),
    );
  }
}