import 'package:flutter/material.dart';

import '../../../core/widgets/app_card.dart';
import '../../auth/data/auth_controller.dart';
import '../../profile/presentation/profile_page.dart';
import 'forum_page.dart';
import 'news_page.dart';
import 'videos_page.dart';

class CommunityHomePage extends StatelessWidget {
  const CommunityHomePage({required this.auth, super.key});

  final AuthController auth;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Perfil y comunidad')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _FeatureCard(
          title: 'Perfil',
          description: 'Consulta tu perfil y actualiza tu foto.',
          icon: Icons.account_circle_outlined,
          onTap: () => _open(context, ProfilePage(auth: auth)),
        ),
        const SizedBox(height: 12),
        _FeatureCard(
          title: 'Noticias',
          description: 'Novedades de facturación electrónica.',
          icon: Icons.newspaper_outlined,
          onTap: () => _open(context, NewsPage(auth: auth)),
        ),
        const SizedBox(height: 12),
        _FeatureCard(
          title: 'Videos',
          description: 'Material audiovisual y reproducción.',
          icon: Icons.video_library_outlined,
          onTap: () => _open(context, VideosPage(auth: auth)),
        ),
        const SizedBox(height: 12),
        _FeatureCard(
          title: 'Foro',
          description: 'Consulta preguntas y participa.',
          icon: Icons.forum_outlined,
          onTap: () => _open(context, ForumPage(auth: auth)),
        ),
      ],
    ),
  );

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Row(
      children: [
        Icon(icon, size: 32),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              Text(description),
            ],
          ),
        ),
        const Icon(Icons.chevron_right),
      ],
    ),
  );
}
