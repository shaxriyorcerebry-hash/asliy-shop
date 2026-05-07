import 'package:flutter/material.dart';

class Product {
  final int id;
  final String title;
  final String store;
  final String price;
  final String? oldPrice;
  final double rating;
  final int reviews;
  final String imageUrl;
  final String category;
  final String description;
  final List<Color> colors;
  final List<String>? sizes;

  const Product({
    required this.id,
    required this.title,
    required this.store,
    required this.price,
    this.oldPrice,
    required this.rating,
    required this.reviews,
    required this.imageUrl,
    required this.category,
    required this.description,
    required this.colors,
    this.sizes,
  });
}
