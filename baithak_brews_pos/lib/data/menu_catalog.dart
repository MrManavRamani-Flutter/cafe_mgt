import '../models/cafe_models.dart';

const List<String> menuCategories = [
  'All',
  'Chai & Bun Maska',
  'Hot & Cold Coffee',
  'Shakes & Coolers',
  'Surti Fusion Bites',
  'Dessert',
];

const List<MenuItemModel> defaultMenuCatalog = [
  // 1. Chai & Bun Maska
  MenuItemModel(
    id: 'm1',
    name: 'Surti Adrak-Elaichi Kulhad Chai',
    category: 'Chai & Bun Maska',
    makingCost: 9,
    sellingPrice: 35,
  ),
  MenuItemModel(
    id: 'm2',
    name: 'Rose-Kesar Shahi Kulhad Chai',
    category: 'Chai & Bun Maska',
    makingCost: 15,
    sellingPrice: 55,
  ),
  MenuItemModel(
    id: 'm3',
    name: 'Masala Bun Maska (Classic)',
    category: 'Chai & Bun Maska',
    makingCost: 14,
    sellingPrice: 45,
  ),
  MenuItemModel(
    id: 'm4',
    name: 'Cheese Chili Garlic Bun Maska',
    category: 'Chai & Bun Maska',
    makingCost: 24,
    sellingPrice: 75,
  ),

  // 2. Hot & Cold Coffee
  MenuItemModel(
    id: 'm5',
    name: 'Classic Hot Cappuccino',
    category: 'Hot & Cold Coffee',
    makingCost: 18,
    sellingPrice: 75,
  ),
  MenuItemModel(
    id: 'm6',
    name: 'Hazelnut / Caramel Hot Latte',
    category: 'Hot & Cold Coffee',
    makingCost: 25,
    sellingPrice: 95,
  ),
  MenuItemModel(
    id: 'm7',
    name: 'Classic Iced Americano',
    category: 'Hot & Cold Coffee',
    makingCost: 14,
    sellingPrice: 75,
  ),
  MenuItemModel(
    id: 'm8',
    name: 'Baithak Signature Cold Coffee',
    category: 'Hot & Cold Coffee',
    makingCost: 24,
    sellingPrice: 99,
  ),
  MenuItemModel(
    id: 'm9',
    name: 'Hazelnut Cold Coffee',
    category: 'Hot & Cold Coffee',
    makingCost: 32,
    sellingPrice: 125,
  ),
  MenuItemModel(
    id: 'm10',
    name: 'Nutella / Biscoff Mocha Frappe',
    category: 'Hot & Cold Coffee',
    makingCost: 45,
    sellingPrice: 149,
  ),

  // 3. Shakes & Coolers
  MenuItemModel(
    id: 'm11',
    name: 'Oreo Crumble Thick Shake',
    category: 'Shakes & Coolers',
    makingCost: 34,
    sellingPrice: 119,
  ),
  MenuItemModel(
    id: 'm12',
    name: 'KitKat Crunch Thick Shake',
    category: 'Shakes & Coolers',
    makingCost: 38,
    sellingPrice: 129,
  ),
  MenuItemModel(
    id: 'm13',
    name: 'Surti Kesar-Mango Thick Shake',
    category: 'Shakes & Coolers',
    makingCost: 40,
    sellingPrice: 139,
  ),
  MenuItemModel(
    id: 'm14',
    name: 'Surti Kala Khatta Mojito',
    category: 'Shakes & Coolers',
    makingCost: 18,
    sellingPrice: 89,
  ),
  MenuItemModel(
    id: 'm15',
    name: 'Mint Lemon Iced Tea',
    category: 'Shakes & Coolers',
    makingCost: 15,
    sellingPrice: 79,
  ),

  // 4. Surti Fusion Bites
  MenuItemModel(
    id: 'm16',
    name: 'Surti Kulhad Pizza (Cheese Burst)',
    category: 'Surti Fusion Bites',
    makingCost: 48,
    sellingPrice: 149,
    isJainAvailable: true,
  ),
  MenuItemModel(
    id: 'm17',
    name: 'Cheese Garlic Khakhra Melt',
    category: 'Surti Fusion Bites',
    makingCost: 26,
    sellingPrice: 89,
    isJainAvailable: true,
  ),
  MenuItemModel(
    id: 'm18',
    name: 'Surti Tadka Masala Maggi',
    category: 'Surti Fusion Bites',
    makingCost: 20,
    sellingPrice: 69,
    isJainAvailable: true,
  ),
  MenuItemModel(
    id: 'm19',
    name: 'Double Cheese Corn Maggi',
    category: 'Surti Fusion Bites',
    makingCost: 32,
    sellingPrice: 99,
    isJainAvailable: true,
  ),
  MenuItemModel(
    id: 'm20',
    name: 'Peri-Peri Loaded Cheese Fries',
    category: 'Surti Fusion Bites',
    makingCost: 35,
    sellingPrice: 119,
  ),
  MenuItemModel(
    id: 'm21',
    name: 'Bombay-Surti Club Grilled Sandwich',
    category: 'Surti Fusion Bites',
    makingCost: 34,
    sellingPrice: 109,
    isJainAvailable: true,
  ),

  // 5. Dessert
  MenuItemModel(
    id: 'm22',
    name: 'Sizzling Brownie with Vanilla Ice Cream',
    category: 'Dessert',
    makingCost: 45,
    sellingPrice: 139,
  ),
];

