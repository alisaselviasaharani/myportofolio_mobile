import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/l10n/app_strings.dart';
import 'package:myportofolio_mobile/data/portfolio_store.dart';
import 'package:myportofolio_mobile/models/user_profile.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/theme/ocean_theme.dart';
import 'package:myportofolio_mobile/utils/snackbar.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/ocean_background.dart';
import 'package:myportofolio_mobile/widgets/ocean_bottom_bar.dart';
import 'package:myportofolio_mobile/widgets/ocean_button.dart';
import 'package:provider/provider.dart';

/// Halaman "Profil": identitas akun yang sedang login (diambil dari
/// `GET /api/v1/auth/me/`), ringkasan jumlah data (dari [PortfolioStore]),
/// dan tombol Login/Logout sesuai [AuthState].
///
/// Saat belum login, kartu identitas meminta pengguna login. Saat token
/// berubah (login atau logout), profil dimuat ulang atau dikosongkan.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final AuthState _auth;
  String? _loadedToken;
  UserProfile? _profile;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _auth = context.read<AuthState>();
    _auth.addListener(_onAuthChanged);
    final token = _auth.token;
    _loadedToken = token;
    if (token != null) {
      _loading = true;
      _fetch(token);
    }
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  /// Memuat ulang profil jika token berubah (login/logout).
  void _onAuthChanged() {
    final token = _auth.token;
    if (token == _loadedToken) {
      return;
    }
    _loadedToken = token;
    setState(() {
      _profile = null;
      _failed = false;
      _loading = token != null;
    });
    if (token != null) {
      _fetch(token);
    }
  }

  Future<void> _fetch(String token) async {
    final api = context.read<ApiClient>();
    try {
      final profile = await api.getProfile(token: token);
      if (!mounted || _loadedToken != token) {
        return;
      }
      setState(() {
        _profile = profile;
        _loading = false;
        _failed = false;
      });
    } catch (_) {
      if (!mounted || _loadedToken != token) {
        return;
      }
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _retry() {
    final token = _loadedToken;
    if (token == null) {
      return;
    }
    setState(() {
      _loading = true;
      _failed = false;
    });
    _fetch(token);
  }

  Future<void> _toggleAuth(bool isLoggedIn) async {
    if (isLoggedIn) {
      await _auth.logout();
      if (!mounted) {
        return;
      }
      showInfoSnackBar(
        context,
        AppStrings.of(context, listen: false).loggedOut,
      );
      return;
    }
    final loggedIn = await ensureLoggedIn(context);
    if (loggedIn && mounted) {
      showInfoSnackBar(
        context,
        AppStrings.of(context, listen: false).get('loginSuccess'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + oceanAppBarHeight;
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;
    final strings = AppStrings.of(context);
    final store = PortfolioStore.instance;
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: oceanAppBar(title: strings.get('profile'), centerTitle: true),
      bottomNavigationBar: const OceanBottomBar(profileSelected: true),
      body: OceanBackground(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, top + 14, 16, 130),
                child: Column(
                  children: [
                    _IdentityCard(
                      isLoggedIn: isLoggedIn,
                      profile: _profile,
                      loading: _loading,
                      failed: _failed,
                      onRetry: _retry,
                    ),
                    const SizedBox(height: 14),
                    ListenableBuilder(
                      listenable: Listenable.merge([
                        store.educations,
                        store.achievements,
                        store.experienceCount,
                        store.favorites,
                      ]),
                      builder: (context, child) => Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _StatTile(
                                  icon: Icons.school,
                                  label: strings.get('Education'),
                                  count: store.educations.value.length,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatTile(
                                  icon: Icons.work,
                                  label: strings.get('Experience'),
                                  count: store.experienceCount.value,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _StatTile(
                                  icon: Icons.workspace_premium,
                                  label: strings.get('Certifications'),
                                  count: store.achievements.value.length,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatTile(
                                  icon: Icons.star,
                                  label: strings.get('favorites'),
                                  count: store.favorites.value.length,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 36),
                      child: OceanButton(
                        label: strings.get(isLoggedIn ? 'Logout' : 'Login'),
                        icon: isLoggedIn ? Icons.logout : Icons.login,
                        onPressed: () => _toggleAuth(isLoggedIn),
                      ),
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
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.isLoggedIn,
    required this.profile,
    required this.loading,
    required this.failed,
    required this.onRetry,
  });

  final bool isLoggedIn;
  final UserProfile? profile;
  final bool loading;
  final bool failed;
  final VoidCallback onRetry;

  /// Huruf pertama nama untuk avatar, atau `?` jika nama kosong.
  static String _initial(UserProfile profile) {
    final name = profile.displayName.trim();
    return name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
  }

  Widget _avatar(Widget child) {
    return CircleAvatar(
      radius: 48,
      backgroundColor: OceanColors.courseChip,
      child: child,
    );
  }

  List<Widget> _content(AppStrings strings) {
    final profile = this.profile;
    if (!isLoggedIn) {
      return [
        _avatar(
          const Icon(Icons.person_outline, size: 48, color: OceanColors.navy),
        ),
        const SizedBox(height: 12),
        Text(
          strings.get('profileNotLoggedIn'),
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: OceanColors.navy,
          ),
        ),
        Text(
          strings.get('profileLoginHint'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, color: OceanColors.navy),
        ),
      ];
    }
    if (profile == null) {
      return [
        _avatar(
          const Icon(Icons.person_outline, size: 48, color: OceanColors.navy),
        ),
        const SizedBox(height: 12),
        if (loading)
          const CircularProgressIndicator()
        else if (failed) ...[
          Text(
            strings.get('profileLoadFailed'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: OceanColors.navy,
            ),
          ),
          TextButton.icon(
            key: const Key('retryProfileButton'),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(strings.get('retry')),
          ),
        ],
      ];
    }
    return [
      _avatar(
        Text(
          _initial(profile),
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w800,
            color: OceanColors.navy,
          ),
        ),
      ),
      const SizedBox(height: 12),
      Text(
        profile.displayName,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: OceanColors.navy,
        ),
      ),
      Text(
        '@${profile.username}',
        style: const TextStyle(fontSize: 15, color: OceanColors.navy),
      ),
      const SizedBox(height: 14),
      _InfoLine(label: 'Username', value: profile.username),
      _InfoLine(
        label: 'Email',
        value: profile.email.isEmpty ? '-' : profile.email,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.9),
            const Color(0xFFD9F1FA).withValues(alpha: 0.85),
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white),
        boxShadow: [
          BoxShadow(
            color: OceanColors.deep.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(children: _content(strings)),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: OceanColors.navy,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: OceanColors.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.count,
  });

  final IconData icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: OceanColors.courseChip,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: OceanColors.purpleSelected, size: 26),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: OceanColors.navy,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: OceanColors.navy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
