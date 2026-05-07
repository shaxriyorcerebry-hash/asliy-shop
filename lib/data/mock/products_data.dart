import 'package:flutter/material.dart';
import '../models/product.dart';

final List<Product> mockProducts = [
   const Product(
    id: 1,
    title: 'Classic T-shirt',
    store: 'My Shopfsa',
    price: '99 000',
    oldPrice: '129 000',
    rating: 4.8,
    reviews: 124,
    imageUrl: 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600&q=80',
    category: 'Kiyim',
    description:
        '100% organik paxtadan tikilgan klassik futbolka. Yumshoq, nafas oluvchi mato va zamonaviy kesim. Kundalik kiyim uchun ideal tanlov.',
    colors: [Color(0xFF0F172A), Color(0xFFFFFFFF), Color(0xFF94A3B8)],
    sizes: ['S', 'M', 'L', 'XL'],
  ),
  const Product(
    id: 2,
    title: 'White Sneakers',
    store: 'Atelier Nordic',
    price: '349 000',
    oldPrice: '399 000',
    rating: 4.9,
    reviews: 312,
    imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600&q=80',
    category: 'Poyabzal',
    description:
        'Minimalistik dizayndagi oq krossovkalar. Yengil, qulay va har qanday kiyimga mos keladi. Premium teridan tayyorlangan.',
    colors: [Color(0xFFFFFFFF), Color(0xFF0F172A), Color(0xFFE5E7EB)],
    sizes: ['39', '40', '41', '42', '43', '44'],
  ),
  const Product(
    id: 3,
    title: 'Wireless Headphones',
    store: 'SoundLab',
    price: '780 000',
    rating: 4.7,
    reviews: 89,
    imageUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600&q=80',
    category: 'Elektronika',
    description:
        'Aktiv shovqinni bartaraf etish texnologiyasiga ega simsiz quloqchinlar. 30 soatgacha batareya quvvati va kristal aniq tovush.',
    colors: [Color(0xFF0F172A), Color(0xFFFFFFFF), Color(0xFF7C3AED)],
  ),
  const Product(
    id: 4,
    title: 'Leather Backpack',
    store: 'Urban Carry',
    price: '520 000',
    oldPrice: '650 000',
    rating: 4.6,
    reviews: 56,
    imageUrl: 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=600&q=80',
    category: 'Aksessuar',
    description:
        'Tabiiy teridan qo\'lda tikilgan zamonaviy ryukzak. Noutbuk uchun maxsus bo\'lim, suv o\'tkazmaydigan astar va keng sig\'im.',
    colors: [Color(0xFF78350F), Color(0xFF0F172A), Color(0xFF44403C)],
  ),
];

Product? getProductById(int id) {
  try {
    return mockProducts.firstWhere((p) => p.id == id);
  } catch (_) {
    return null;
  }
}

List<Product> getRelatedProducts(int id) {
  return mockProducts.where((p) => p.id != id).toList();
}
