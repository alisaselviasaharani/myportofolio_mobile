import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/l10n/app_strings.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/theme/ocean_theme.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';

/// Tombol aksi berbentuk kartu pastel untuk satu [ItemHomepage].
///
/// Warna latar dibaca dari `item.color`, warna ikon dari `item.iconColor`,
/// dan teks memakai biru tua. Menekan kartu menampilkan SnackBar
/// "Kamu telah menekan tombol [Nama Tombol]!", lalu membuka halaman tujuan
/// (`item.pageBuilder`) dengan `Navigator.push()` jika item punya tujuan.
class ItemCard extends StatelessWidget {
  final ItemHomepage item;

  const ItemCard(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final label = strings.get(item.name);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: OceanColors.deep.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        clipBehavior: Clip.antiAlias,
        // Warna latar diambil dari model, jadi tiap tombol punya warna sendiri.
        color: item.color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.7)),
        ),
        child: InkWell(
          // Aksi ketika kartu ditekan oleh pengguna.
          onTap: () async {
            // Kartu dengan aksi khusus (Login/Logout) menangani dirinya sendiri.
            final customTap = item.onTap;
            if (customTap != null) {
              await customTap(context);
              return;
            }
            // Menampilkan SnackBar dengan pesan interaktif.
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    strings.get('pressedButton').replaceAll('{name}', label),
                  ),
                ),
              );
            // Navigate ke halaman tujuan milik item (jika ada).
            final pageBuilder = item.pageBuilder;
            if (pageBuilder != null) {
              // Route guard: halaman terproteksi butuh login lebih dulu.
              if (item.requiresSuperuser) {
                final allowed = await ensureSuperuser(context);
                if (!allowed || !context.mounted) return;
              } else if (item.requiresAuth) {
                final loggedIn = await ensureLoggedIn(context);
                if (!loggedIn || !context.mounted) return;
              }
              Navigator.push(context, MaterialPageRoute(builder: pageBuilder));
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, color: item.iconColor, size: 40.0),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: OceanColors.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 15.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
