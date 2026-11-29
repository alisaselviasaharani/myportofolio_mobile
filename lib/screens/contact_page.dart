import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/theme/ocean_theme.dart';
import 'package:myportofolio_mobile/utils/snackbar.dart';
import 'package:myportofolio_mobile/utils/validators.dart';
import 'package:myportofolio_mobile/widgets/illustrations.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/ocean_background.dart';
import 'package:myportofolio_mobile/widgets/ocean_bottom_bar.dart';
import 'package:myportofolio_mobile/widgets/ocean_button.dart';
import 'package:myportofolio_mobile/widgets/page_parts.dart';
import 'package:url_launcher/url_launcher.dart';

/// Membuka [uri] (mailto:) di aplikasi email. `true` jika berhasil dibuka.
/// Dibuat sebagai tipe agar bisa diganti palsu di test.
typedef EmailLauncher = Future<bool> Function(Uri uri);

Future<bool> _launchEmailApp(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Menyusun tautan `mailto:` ke [contactRecipientEmail] dengan subjek dan isi
/// pesan sudah terisi. Spasi dan baris baru di-encode %20/%0A (bukan `+`)
/// supaya tampil benar di Gmail.
Uri buildContactMailto({
  required String name,
  required String email,
  required String message,
}) {
  final subject = '[MyPortfolio] Pesan dari $name';
  final body = 'Nama  : $name\nEmail : $email\n\nPesan:\n$message\n';
  return Uri(
    scheme: 'mailto',
    path: contactRecipientEmail,
    query:
        'subject=${Uri.encodeComponent(subject)}'
        '&body=${Uri.encodeComponent(body)}',
  );
}

/// Halaman "Contact Me": daftar kontak (Email, LinkedIn, GitHub)
/// dan formulir "Send Me a Message" (nama, email, pesan maks. 500 karakter).
///
/// Tombol kirim membuka aplikasi email di HP dengan pesan sudah terisi
/// (tanpa server): pesan baru terkirim setelah pengguna menekan Kirim di sana.
class ContactPage extends StatefulWidget {
  const ContactPage({super.key, this.emailLauncher});

  /// Pembuka aplikasi email. Bawaannya `url_launcher`; bisa diganti pada test.
  final EmailLauncher? emailLauncher;

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  static const int _nameMaxLength = 100;
  static const int _messageMaxLength = 500;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  bool _isSending = false;

  /// Validasi, lalu buka aplikasi email dengan pesan terisi. Jika tidak ada
  /// aplikasi email, pesan disalin ke clipboard agar bisa ditempel manual.
  Future<void> _submit() async {
    if (_isSending || !_formKey.currentState!.validate()) {
      return;
    }
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final message = _messageController.text.trim();
    final uri = buildContactMailto(name: name, email: email, message: message);

    setState(() => _isSending = true);
    var opened = false;
    try {
      opened = await (widget.emailLauncher ?? _launchEmailApp)(uri);
    } catch (_) {
      opened = false;
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
    if (!mounted) return;

    if (!opened) {
      // Tidak di-await: di test (dan platform tanpa clipboard) panggilan ini
      // bisa tidak pernah selesai, dan SnackBar tidak akan muncul.
      unawaited(
        Clipboard.setData(ClipboardData(text: message)).catchError((_) {}),
      );
      showInfoSnackBar(
        context,
        'Tidak ada aplikasi email yang bisa dibuka. Pesanmu sudah disalin; '
        'kirim manual ke $contactRecipientEmail.',
        duration: const Duration(seconds: 8),
      );
      return;
    }
    showInfoSnackBar(
      context,
      'Aplikasi email dibuka. Tekan Kirim di sana untuk mengirim pesan.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + oceanAppBarHeight;
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: oceanAppBar(
        title: 'My Portfolio',
        centerTitle: true,
        actions: const [OceanAvatarAction()],
      ),
      drawer: const LeftDrawer(selected: DrawerDestination.contact),
      // Disembunyikan saat papan ketik terbuka agar tidak menutupi isian.
      bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
          ? null
          : const OceanBottomBar(),
      body: OceanBackground(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, top + 10, 16, 120),
                child: Column(
                  children: [
                    const HeroBanner(
                      mascotAsset: 'assets/images/nailong_swim.gif',
                      mascotWidth: 140,
                      title: 'Contact Me',
                      subtitle:
                          'Mari terhubung dan berkolaborasi! '
                          'Saya senang berdiskusi dengan Anda. 💙',
                      decoration: SeahorseMascot(height: 58),
                    ),
                    const SizedBox(height: 14),
                    const _ContactLinks(),
                    const SizedBox(height: 14),
                    _buildMessageCard(),
                    const SizedBox(height: 16),
                    const CrabMascot(width: 96),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageCard() {
    return GlassPanel(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.chat, color: Color(0xFF3B82F6), size: 28),
                SizedBox(width: 10),
                Text(
                  'Send Me a Message',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: OceanColors.navy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('contactNameField'),
              controller: _nameController,
              maxLength: _nameMaxLength,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: oceanInputDecoration(
                hint: 'Nama lengkap *',
                prefixIcon: const Icon(Icons.person_outline),
              ),
              validator: (value) => FormValidators.requiredText(
                value,
                fieldName: 'Nama lengkap',
                maxLength: _nameMaxLength,
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const Key('contactEmailField'),
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: oceanInputDecoration(
                hint: 'Email *',
                prefixIcon: const Icon(Icons.mail_outline),
              ),
              validator: FormValidators.requiredEmail,
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const Key('contactMessageField'),
              controller: _messageController,
              maxLength: _messageMaxLength,
              minLines: 4,
              maxLines: 6,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: oceanInputDecoration(
                hint: 'Tulis pesan Anda...',
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(bottom: 60),
                  child: Icon(Icons.chat_bubble_outline),
                ),
                showCounter: true,
              ),
              validator: (value) => FormValidators.requiredText(
                value,
                fieldName: 'Pesan',
                maxLength: _messageMaxLength,
              ),
            ),
            const SizedBox(height: 12),
            OceanButton(
              label: _isSending ? 'Membuka email...' : 'Kirim lewat Email',
              icon: Icons.send,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

/// Data satu baris kontak.
class _ContactItem {
  const _ContactItem({
    required this.name,
    required this.value,
    required this.icon,
    required this.color,
    this.badge,
  });

  final String name;
  final String value;
  final IconData icon;
  final Color color;
  final String? badge;
}

class _ContactLinks extends StatelessWidget {
  const _ContactLinks();

  static const List<_ContactItem> _items = [
    _ContactItem(
      name: 'Email',
      value: 'alisa.selvia@ui.ac.id',
      icon: Icons.mail,
      color: Color(0xFF2F80ED),
    ),
    _ContactItem(
      name: 'LinkedIn',
      value: 'linkedin.com/in/alisaselviasaharani',
      icon: Icons.work,
      color: Color(0xFF0A66C2),
      badge: 'in',
    ),
    _ContactItem(
      name: 'GitHub',
      value: 'github.com/alisaselviasaharani',
      icon: Icons.pets,
      color: Color(0xFF24292F),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [for (final item in _items) _ContactRow(item: item)],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.item});

  final _ContactItem item;

  @override
  Widget build(BuildContext context) {
    final badge = item.badge;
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
          onTap: () {
            Clipboard.setData(ClipboardData(text: item.value));
            showInfoSnackBar(context, '${item.name} disalin: ${item.value}');
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: item.color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: badge != null
                      ? Text(
                          badge,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : Icon(item.icon, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: OceanColors.navy,
                        ),
                      ),
                      Text(
                        item.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: OceanColors.deep,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.open_in_new,
                  color: OceanColors.deep,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
