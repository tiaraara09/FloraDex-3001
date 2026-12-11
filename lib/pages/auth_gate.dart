import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:provider/provider.dart';

import 'package:floradex_3001/providers/auth_provider.dart';
import 'package:floradex_3001/providers/profile_provider.dart';
import 'package:floradex_3001/providers/favorite_provider.dart';
import 'package:floradex_3001/pages/login_page.dart';
import 'package:floradex_3001/pages/home_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();

    return StreamBuilder<User?>(
      stream: auth.authStateChanges,
      initialData: auth.currentUser,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return const LoginPage();
        }

        return AuthenticatedHome(
          key: ValueKey(user.uid),
          user: user,
        );
      },
    );
  }
}

class AuthenticatedHome extends StatefulWidget {
  final User user;

  const AuthenticatedHome({
    super.key,
    required this.user,
  });

  @override
  State<AuthenticatedHome> createState() =>
      _AuthenticatedHomeState();
}

class _AuthenticatedHomeState extends State<AuthenticatedHome> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    await Future.wait([
      context.read<ProfileProvider>().loadForUser(
            widget.user.uid,
            widget.user.email ?? '',
          ),
      context.read<FavoriteProvider>().loadForUser(
            widget.user.uid,
          ),
    ]);

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return const HomePage();
  }
}