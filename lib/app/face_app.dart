import 'package:flutter/material.dart';

import 'home_page.dart';
import 'theme.dart';

class FaceApp extends StatelessWidget {
  const FaceApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FACe',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    home: const HomePage(),
  );
}
