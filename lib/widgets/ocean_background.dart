import 'package:material_ui/material_ui.dart';

import 'package:myportofolio_mobile/widgets/ocean_bubbles.dart';

// latar bawah laut, ada kabut putih biar kartu mudah dibaca
class OceanBackground extends StatelessWidget {
  const OceanBackground({super.key, required this.child});

  final Widget child;

  static const String assetPath = 'assets/images/ocean_bg.jpg';

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Image.asset(
            assetPath,
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            errorBuilder: (context, error, stackTrace) =>
                const _GradientFallback(),
          ),
        ),
        // kabut pucat, pekat di atas memudar ke dasar laut
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.6, 0.85, 1.0],
                colors: [
                  Color(0xEBC3EEFA),
                  Color(0xEBD5F2FC),
                  Color(0xB3D5F2FC),
                  Color(0x00D5F2FC),
                ],
              ),
            ),
          ),
        ),
        const Positioned.fill(child: OceanBubbles()),
        child,
      ],
    );
  }
}

class _GradientFallback extends StatelessWidget {
  const _GradientFallback();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE3F7FF), Color(0xFFBCEBF8), Color(0xFF93DAEE)],
        ),
      ),
    );
  }
}
