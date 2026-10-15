import 'package:flutter/material.dart';
import '../../domain/entities/store_category_entity.dart';

class StoreDefaultCategories {
  static const List<StoreCategoryEntity> fallbackCategories = [
    StoreCategoryEntity(
      id: 'apparel',
      name: 'Apparel & Merch',
      slug: 'apparel',
      description: 'Official Peers Community hoodies, tees & caps',
      iconUrl: '',
      imageUrl: '',
      displayOrder: 1,
      isActive: true,
      productsCount: 12,
    ),
    StoreCategoryEntity(
      id: 'stationery',
      name: 'Stationery & Notes',
      slug: 'stationery',
      description: 'Executive notebooks, pens & desk sets',
      iconUrl: '',
      imageUrl: '',
      displayOrder: 2,
      isActive: true,
      productsCount: 8,
    ),
    StoreCategoryEntity(
      id: 'drinkware',
      name: 'Drinkware & Bottles',
      slug: 'drinkware',
      description: 'Thermal tumblers, flasks & ceramic mugs',
      iconUrl: '',
      imageUrl: '',
      displayOrder: 3,
      isActive: true,
      productsCount: 6,
    ),
    StoreCategoryEntity(
      id: 'tech',
      name: 'Tech & Workspace',
      slug: 'tech',
      description: 'Wireless pads, hubs & desk mats',
      iconUrl: '',
      imageUrl: '',
      displayOrder: 4,
      isActive: true,
      productsCount: 10,
    ),
    StoreCategoryEntity(
      id: 'lifestyle',
      name: 'Lifestyle & Gifts',
      slug: 'lifestyle',
      description: 'Badges, tote bags & peer gift packs',
      iconUrl: '',
      imageUrl: '',
      displayOrder: 5,
      isActive: true,
      productsCount: 7,
    ),
  ];

  static IconData getCategoryIcon(String slugOrName) {
    final lower = slugOrName.toLowerCase();
    if (lower.contains('apparel') || lower.contains('clothing') || lower.contains('merch') || lower.contains('wear')) {
      return Icons.checkroom_outlined;
    }
    if (lower.contains('stationery') || lower.contains('note') || lower.contains('book') || lower.contains('diary')) {
      return Icons.menu_book_outlined;
    }
    if (lower.contains('drink') || lower.contains('bottle') || lower.contains('mug') || lower.contains('cup')) {
      return Icons.coffee_outlined;
    }
    if (lower.contains('tech') || lower.contains('electron') || lower.contains('desk') || lower.contains('gadget')) {
      return Icons.devices_outlined;
    }
    if (lower.contains('life') || lower.contains('gift') || lower.contains('bag') || lower.contains('badge')) {
      return Icons.card_giftcard_outlined;
    }
    return Icons.category_outlined;
  }
}
