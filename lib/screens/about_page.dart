import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/l10n/app_strings.dart';
import 'package:myportofolio_mobile/screens/achievement_list_screen.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/screens/skills_page.dart';
import 'package:myportofolio_mobile/theme/ocean_theme.dart';
import 'package:myportofolio_mobile/utils/snackbar.dart';
import 'package:myportofolio_mobile/widgets/illustrations.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/mascots.dart';
import 'package:myportofolio_mobile/widgets/ocean_background.dart';
import 'package:myportofolio_mobile/widgets/ocean_bottom_bar.dart';
import 'package:myportofolio_mobile/widgets/page_parts.dart';
import 'package:url_launcher/url_launcher.dart';

/// Pembuka tautan luar. Dibuat sebagai tipe agar bisa diganti palsu di test.
typedef LinkLauncher = Future<bool> Function(Uri uri);

Future<bool> _launchLink(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Halaman "About Me": foto, nama, bio, data singkat (NPM dan program studi),
/// tautan sosial media, dan jalan pintas ke halaman portofolio lain.
/// Isinya mengikuti halaman About Me di website.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key, this.linkLauncher});

  /// Pembuka tautan. Bawaannya `url_launcher`; bisa diganti pada test.
  final LinkLauncher? linkLauncher;

  static const String name = 'Alisa Selvia Saharani';
  static const String npm = '2506618433';

  static final List<_Social> _socials = [
    _Social(
      key: 'aboutGithub',
      name: 'GitHub',
      icon: Icons.pets,
      color: const Color(0xFF24292F),
      uri: Uri.parse('https://github.com/alisaselviasaharani'),
    ),
    _Social(
      key: 'aboutLinkedin',
      name: 'LinkedIn',
      icon: Icons.work,
      color: const Color(0xFF0A66C2),
      uri: Uri.parse('https://www.linkedin.com/in/alisaselviasaharani'),
    ),
    _Social(
      key: 'aboutEmail',
      name: 'Email',
      icon: Icons.mail,
      color: const Color(0xFF2F80ED),
      uri: Uri.parse('mailto:alisa.selvia@ui.ac.id'),
    ),
  ];

  /// Membuka [social]. Jika gagal, alamatnya disalin agar bisa ditempel.
  Future<void> _open(
    BuildContext context,
    _Social social,
    AppStrings strings,
  ) async {
    var opened = false;
    try {
      opened = await (linkLauncher ?? _launchLink)(social.uri);
    } catch (_) {
      opened = false;
    }
    if (opened || !context.mounted) return;

    // Tidak di-await: di test (dan platform tanpa clipboard) panggilan ini
    // bisa tidak pernah selesai, dan SnackBar tidak akan muncul.
    unawaited(
      Clipboard.setData(ClipboardData(text: social.uri.toString()))
          .catchError((_) {}),
    );
    showInfoSnackBar(
      context,
      '${social.name} ${strings.get('linkFailed')} ${social.uri}',
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final top = MediaQuery.paddingOf(context).top + oceanAppBarHeight;
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: oceanAppBar(
        title: 'My Portfolio',
        centerTitle: true,
        actions: const [OceanAvatarAction()],
      ),
      drawer: const LeftDrawer(selected: DrawerDestination.about),
      bottomNavigationBar: const OceanBottomBar(),
      body: OceanBackground(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, top + 10, 16, 120),
                child: Column(
                  children: [
                    HeroBanner(
                      mascotAsset: 'assets/images/nailong_swim.gif',
                      mascotWidth: 118,
                      sparkles: true,
                      title: strings.get('About Me'),
                      subtitle: strings.get('aboutSubtitle'),
                      decoration: const ClownfishMascot(width: 48),
                    ),
                    const SizedBox(height: 14),
                    _buildProfileCard(context, strings),
                    const SizedBox(height: 14),
                    _buildShortcuts(context, strings),
                    const SizedBox(height: 16),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StarfishMascot(size: 52),
                        StarfishMascot(size: 44),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, AppStrings strings) {
    return GlassPanel(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 62,
            backgroundColor: Colors.white,
            child: CircleAvatar(
              radius: 57,
              backgroundImage: AssetImage('assets/images/alisa.png'),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            strings.get('aboutKicker'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: OceanColors.deep,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: OceanColors.navy,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            strings.get('aboutBio'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: OceanColors.navy,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: _Fact(label: 'NPM', value: npm),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Fact(
                  label: strings.get('Program'),
                  value: strings.get('studyProgram'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final social in _socials)
                _SocialChip(
                  social: social,
                  onTap: () => _open(context, social, strings),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShortcuts(BuildContext context, AppStrings strings) {
    return GlassPanel(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          _ShortcutRow(
            key: const Key('aboutEducation'),
            icon: Icons.school,
            color: const Color(0xFF6C4FD8),
            title: strings.get('Education'),
            description: strings.get('aboutEducationDesc'),
            onTap: () => _push(context, const EducationListScreen()),
          ),
          _ShortcutRow(
            key: const Key('aboutExperience'),
            icon: Icons.work,
            color: const Color(0xFF4A56C4),
            title: strings.get('Experience'),
            description: strings.get('aboutExperienceDesc'),
            onTap: () => _push(context, const ExperienceListScreen()),
          ),
          _ShortcutRow(
            key: const Key('aboutAchievements'),
            icon: Icons.emoji_events,
            color: const Color(0xFF9A3FC4),
            title: strings.get('Achievements'),
            description: strings.get('aboutAchievementsDesc'),
            onTap: () => _push(context, const AchievementListScreen()),
          ),
          _ShortcutRow(
            key: const Key('aboutSkills'),
            icon: Icons.psychology,
            color: const Color(0xFFE0409A),
            title: strings.get('Skills & Interests'),
            description: strings.get('aboutSkillsDesc'),
            onTap: () => _push(context, const SkillsPage()),
          ),
        ],
      ),
    );
  }
}

class _Social {
  const _Social({
    required this.key,
    required this.name,
    required this.icon,
    required this.color,
    required this.uri,
  });

  final String key;
  final String name;
  final IconData icon;
  final Color color;
  final Uri uri;
}

/// Satu kotak data singkat, mis. NPM atau Program.
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFCFEAF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: OceanColors.deep,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: OceanColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialChip extends StatelessWidget {
  const _SocialChip({required this.social, required this.onTap});

  final _Social social;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: social.color,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key(social.key),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(social.icon, color: Colors.white, size: 20),
              const SizedBox(width: 6),
              Text(
                social.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Satu baris jalan pintas ke halaman lain.
class _ShortcutRow extends StatelessWidget {
  const _ShortcutRow({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFCFEAF5)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: OceanColors.navy,
                        ),
                      ),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                          color: OceanColors.navy,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: OceanColors.navy),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
