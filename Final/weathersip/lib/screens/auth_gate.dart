import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../providers/water_provider.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'main_navigation_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return const LoginScreen();
        }

        return AuthenticatedSession(
          key: ValueKey(user.uid),
          uid: user.uid,
        );
      },
    );
  }
}

class AuthenticatedSession extends StatefulWidget {
  final String uid;

  const AuthenticatedSession({
    super.key,
    required this.uid,
  });

  @override
  State<AuthenticatedSession> createState() =>
      _AuthenticatedSessionState();
}

class _AuthenticatedSessionState
    extends State<AuthenticatedSession> {
  late Future<void> _bindingFuture;

  @override
  void initState() {
    super.initState();
    _bindUser();
  }

  void _bindUser() {
    _bindingFuture =
        context.read<WaterProvider>().bindUser(widget.uid);
  }

  @override
  void dispose() {
    context.read<WaterProvider>().clearUser(widget.uid);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _bindingFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 50,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Failed to load your water data.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(_bindUser);
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return const MainNavigationScreen();
      },
    );
  }
}