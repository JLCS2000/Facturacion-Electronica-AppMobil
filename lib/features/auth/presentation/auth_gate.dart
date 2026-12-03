import 'package:flutter/material.dart';

import '../../../app/home_page.dart';
import '../data/auth_controller.dart';
import 'auth_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({required this.auth, super.key});
  final AuthController auth;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: auth,
    builder: (context, _) {
      if (auth.initializing) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (!auth.signedIn) return AuthPage(auth: auth, mode: AuthMode.login);
      if (auth.mustChangePassword) {
        return AuthPage(auth: auth, mode: AuthMode.forcedChange);
      }
      return HomePage(auth: auth);
    },
  );
}
