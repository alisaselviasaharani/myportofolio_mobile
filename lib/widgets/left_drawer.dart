import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/l10n/app_strings.dart';
import 'package:myportofolio_mobile/screens/about_page.dart';
import 'package:myportofolio_mobile/screens/achievement_form.dart';
import 'package:myportofolio_mobile/screens/achievement_list_screen.dart';
import 'package:myportofolio_mobile/screens/contact_page.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/settings_screen.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/screens/skills_page.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/theme/ocean_theme.dart';
import 'package:myportofolio_mobile/utils/logout.dart';
import 'package:myportofolio_mobile/utils/snackbar.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/illustrations.dart';
import 'package:myportofolio_mobile/widgets/ocean_background.dart';
import 'package:provider/provider.dart';

/// Tujuan pada drawer; dipakai untuk menandai item yang sedang aktif.
enum DrawerDestination {
  home,
  education,
  educationList,
  experience,
  certification,
  certificationList,
  experienceList,
  skills,
  contact,
  about,
  settings,
}

/// Drawer navigasi yang dipakai bersama oleh semua halaman.
///
/// Setiap halaman mengisi [selected] dengan tujuannya sendiri agar item
/// tersebut tampil tersorot.
class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key, this.selected});

  final DrawerDestination? selected;

  /// Mengganti halaman saat ini dengan [page] (`Navigator.pushReplacement`).
  void _go(BuildContext context, Widget page) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  /// Halaman Add ... hanya untuk superuser: jika belum login buka LoginScreen
  /// dulu, dan akun login biasa ditolak dengan SnackBar.
  Future<void> _goProtected(BuildContext context, Widget page) async {
    final allowed = await ensureSuperuser(context);
    if (!allowed || !context.mounted) return;
    _go(context, page);
  }

  /// Membuka LoginScreen; jika berhasil, drawer ditutup.
  Future<void> _login(BuildContext context) async {
    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !context.mounted) return;
    showInfoSnackBar(
      context,
      AppStrings.of(context, listen: false).get('loginSuccess'),
    );
    Navigator.pop(context);
  }

  /// Logout: cabut token di server (apa pun hasilnya sesi lokal dibersihkan),
  /// lalu kembali ke halaman Login.
  Future<void> _logout(BuildContext context) => logoutAndShowLogin(
    context,
    message: AppStrings.of(context, listen: false).loggedOut,
  );

  @override
  Widget build(BuildContext context) {
    // Dibaca reaktif: tile Login/Logout berganti saat state login berubah.
    final auth = context.watch<AuthState>();
    final isLoggedIn = auth.isLoggedIn;
    // Tile Add ... hanya untuk superuser (tamu masih melihatnya dan diminta login).
    final showWrite = auth.showWriteActions;
    final strings = AppStrings.of(context);
    return Drawer(
      backgroundColor: const Color(0xFFE6F6FC),
      width: 310,
      shape: const RoundedRectangleBorder(),
      child: OceanBackground(
        child: Stack(
          children: [
            ListView(
              padding: EdgeInsets.zero,
              children: [
                const _DrawerHeader(),
                const SizedBox(height: 10),
                _DrawerTile(
                  icon: Icons.home_outlined,
                  title: strings.get('Home'),
                  selected: selected == DrawerDestination.home,
                  onTap: () => _go(context, MyHomePage()),
                ),
                if (showWrite)
                  _DrawerTile(
                    icon: Icons.school_outlined,
                    title: strings.get('Add Education'),
                    selected: selected == DrawerDestination.education,
                    onTap: () =>
                        _goProtected(context, const EducationFormPage()),
                  ),
                _DrawerTile(
                  icon: Icons.history_edu_outlined,
                  title: strings.get('My Education'),
                  selected: selected == DrawerDestination.educationList,
                  onTap: () => _go(context, const EducationListScreen()),
                ),
                _DrawerTile(
                  icon: Icons.work_history_outlined,
                  title: strings.get('My Experience'),
                  selected: selected == DrawerDestination.experienceList,
                  onTap: () => _go(context, const ExperienceListScreen()),
                ),
                _DrawerTile(
                  icon: Icons.military_tech_outlined,
                  title: strings.get('My Certification'),
                  selected: selected == DrawerDestination.certificationList,
                  onTap: () => _go(context, const AchievementListScreen()),
                ),
                if (showWrite)
                  _DrawerTile(
                    icon: Icons.work_outline,
                    title: strings.get('Add Experience'),
                    selected: selected == DrawerDestination.experience,
                    onTap: () =>
                        _goProtected(context, const ExperienceFormPage()),
                  ),
                if (showWrite)
                  _DrawerTile(
                    icon: Icons.workspace_premium_outlined,
                    title: strings.get('Add Certification'),
                    selected: selected == DrawerDestination.certification,
                    onTap: () =>
                        _goProtected(context, const AchievementFormPage()),
                  ),
                _DrawerTile(
                  icon: Icons.psychology_outlined,
                  title: strings.get('My Skills'),
                  selected: selected == DrawerDestination.skills,
                  onTap: () => _go(context, const SkillsPage()),
                ),
                _DrawerTile(
                  icon: Icons.contact_mail_outlined,
                  title: strings.get('Contact Me'),
                  selected: selected == DrawerDestination.contact,
                  onTap: () => _go(context, const ContactPage()),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  child: Divider(color: Color(0xFF9FD3E6), height: 1),
                ),
                _DrawerTile(
                  icon: Icons.info_outline,
                  title: strings.get('About Me'),
                  selected: selected == DrawerDestination.about,
                  onTap: () => _go(context, const AboutPage()),
                ),
                _DrawerTile(
                  icon: Icons.settings_outlined,
                  title: strings.settings,
                  selected: selected == DrawerDestination.settings,
                  onTap: () => _go(context, const SettingsScreen()),
                ),
                if (isLoggedIn)
                  _DrawerTile(
                    icon: Icons.logout,
                    title: strings.get('Logout'),
                    selected: false,
                    onTap: () => _logout(context),
                  )
                else
                  _DrawerTile(
                    icon: Icons.login,
                    title: strings.get('Login'),
                    selected: false,
                    onTap: () => _login(context),
                  ),
                const SizedBox(height: 120),
              ],
            ),
            // Kepiting di dasar laut.
            const Positioned(
              left: 70,
              bottom: 22,
              child: CrabMascot(width: 92),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kepala drawer: gradasi biru bergelombang, foto, nama, dan kuda laut.
class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ClipPath(
      clipper: const WaveClipper(depth: 26),
      child: Container(
        height: 214 + top,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [OceanColors.headerTop, OceanColors.headerBottom],
          ),
        ),
        child: Stack(
          children: [
            // Gelembung hiasan.
            for (final b in const [
              (right: 40.0, top: 28.0, size: 18.0),
              (right: 16.0, top: 74.0, size: 10.0),
              (right: 84.0, top: 12.0, size: 8.0),
            ])
              Positioned(
                right: b.right,
                top: b.top + top,
                child: Container(
                  width: b.size,
                  height: b.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ),
            Positioned(
              right: 14,
              top: 70 + top,
              child: const SeahorseMascot(height: 84),
            ),
            Positioned(
              left: 20,
              top: 24 + top,
              right: 20,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 38,
                      backgroundImage: AssetImage('assets/images/alisa.png'),
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Alisa Selvia Saharani',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Computer Science Student',
                    style: TextStyle(fontSize: 15, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      child: ListTile(
        selected: selected,
        selectedColor: OceanColors.navy,
        selectedTileColor: const Color(0xFFBFE9F8),
        iconColor: OceanColors.navy,
        textColor: OceanColors.navy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        leading: Icon(icon, size: 28),
        title: Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        onTap: onTap,
      ),
    );
  }
}
