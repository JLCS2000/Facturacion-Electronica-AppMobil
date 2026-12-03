import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../features/auth/data/auth_controller.dart';
import '../features/auth/data/session_store.dart';
import '../features/auth/presentation/auth_gate.dart';
import 'theme.dart';

class FaceApp extends StatefulWidget {
  const FaceApp({super.key, this.controller});
  final AuthController? controller;
  @override
  State<FaceApp> createState() => _FaceAppState();
}

class _FaceAppState extends State<FaceApp> {
  late final AuthController auth;
  @override
  void initState() {
    super.initState();
    auth =
        widget.controller ??
        AuthController(
          api: ApiClient(baseUrl: AppConfig.apiBaseUrl),
          store: const SecureSessionStore(FlutterSecureStorage()),
          enrollment: AppConfig.captainEnrollment,
        );
    auth.restore().catchError((Object _) {});
  }

  @override
  void dispose() {
    if (widget.controller == null) auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FACe',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    home: AuthGate(auth: auth),
  );
}
