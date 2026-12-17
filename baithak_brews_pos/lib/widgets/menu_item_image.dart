import 'package:flutter/material.dart';
import '../models/cafe_models.dart';

class MenuItemImage extends StatelessWidget {
  final MenuItemModel item;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;

  const MenuItemImage({
    super.key,
    required this.item,
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
  });

  IconData _fallbackIcon() {
    switch (item.category) {
      case 'Chai & Bun Maska':
        return Icons.emoji_food_beverage;
      case 'Hot & Cold Coffee':
        return Icons.coffee;
      case 'Shakes & Coolers':
        return Icons.local_bar;
      case 'Surti Fusion Bites':
        return Icons.local_pizza;
      case 'Dessert':
        return Icons.cake;
      case 'Combos':
        return Icons.stars;
      default:
        return Icons.fastfood;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: item.imageAsset != null
          ? Image.asset(
              item.imageAsset!,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _fallbackBox(),
            )
          : _fallbackBox(),
    );
  }

  Widget _fallbackBox() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFF6EFE6),
      child: Center(
        child: Icon(
          _fallbackIcon(),
          color: const Color(0xFFC65D3B),
          size: (height ?? 48) * 0.48,
        ),
      ),
    );
  }
}

