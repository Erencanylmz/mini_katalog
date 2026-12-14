import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Yatay kayan, ikonlu ve animasyonlu kategori seçici.
class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  static IconData iconFor(String category) {
    const icons = {
      'Tümü': Icons.apps_rounded,
      'Telefon': Icons.smartphone_rounded,
      'Bilgisayar': Icons.laptop_mac_rounded,
      'Tablet': Icons.tablet_mac_rounded,
      'Aksesuar': Icons.headphones_rounded,
      'Elektronik': Icons.devices_other_rounded,
      'Takı': Icons.diamond_outlined,
      'Erkek Giyim': Icons.man_rounded,
      'Kadın Giyim': Icons.woman_rounded,
      'Kulaklık': Icons.headphones_rounded,
      'Hoparlör': Icons.speaker_rounded,
      'Saat': Icons.watch_rounded,
    };
    return icons[category] ?? Icons.category_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == selected;
          final color = isSelected ? Colors.white : AppTheme.textGrey;

          return GestureDetector(
            onTap: () => onSelected(category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                gradient: isSelected ? AppTheme.mainGradient : null,
                color: isSelected ? null : AppTheme.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(iconFor(category), size: 17, color: color),
                  const SizedBox(width: 6),
                  Text(
                    category,
                    style: TextStyle(color: color, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
