import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Kampanya kartının verisi.
class _Promo {
  const _Promo({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
  });

  final String tag;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
}

/// Kendiliğinden kayan kampanya slider'ı (PageView + nokta göstergesi).
/// Görseller kod ile (gradyan + ikon) çizilir.
class PromoCarousel extends StatefulWidget {
  const PromoCarousel({super.key});

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  static const List<_Promo> _promos = [
    _Promo(
      tag: 'YENİ SEZON',
      title: 'Akıllı Telefon Haftası',
      subtitle: "Seçili modellerde %15'e varan indirim",
      icon: Icons.smartphone_rounded,
      colors: [Color(0xFF7C5CFF), Color(0xFF4F46E5)],
    ),
    _Promo(
      tag: 'FIRSAT',
      title: 'Bilgisayarlarda Kargo Bedava',
      subtitle: 'Tüm dizüstü bilgisayarlarda geçerli',
      icon: Icons.laptop_mac_rounded,
      colors: [Color(0xFF06B6D4), Color(0xFF3B82F6)],
    ),
    _Promo(
      tag: 'AKSESUAR',
      title: '2 Al 1 Öde',
      subtitle: 'Kılıf, şarj aleti ve kulaklıklarda',
      icon: Icons.headphones_rounded,
      colors: [Color(0xFFFF5C8A), Color(0xFFF97316)],
    ),
  ];

  final PageController _controller = PageController(viewportFraction: 0.92);
  Timer? _timer;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    // Her 4 saniyede bir sonraki kampanyaya geç.
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients) return;
      final next = (_current + 1) % _promos.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 150,
          child: PageView.builder(
            controller: _controller,
            itemCount: _promos.length,
            onPageChanged: (index) => setState(() => _current = index),
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: _PromoCard(promo: _promos[index]),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_promos.length, (index) {
            final active = index == _current;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: active ? AppTheme.primary : AppTheme.surfaceHigh,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.promo});

  final _Promo promo;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: promo.colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Dekoratif daireler ve büyük ikon
          Positioned(
            right: 30,
            top: -30,
            child: Container(
              width: 90,
              height: 90,
              decoration: const BoxDecoration(
                color: Color(0x1AFFFFFF),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: -24,
            bottom: -24,
            child: Icon(promo.icon, size: 140, color: const Color(0x33FFFFFF)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 100, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0x33FFFFFF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    promo.tag,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  promo.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  promo.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xDDFFFFFF), fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
