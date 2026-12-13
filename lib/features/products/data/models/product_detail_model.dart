import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

@immutable
class ProductDetail extends Equatable {
  const ProductDetail({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.availabilityStatus,
    required this.shippingInformation,
    required this.warrantyInformation,
    required this.thumbnail,
    required this.images,
    required this.tags,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String brand;
  final String availabilityStatus;
  final String shippingInformation;
  final String warrantyInformation;
  final String thumbnail;
  final List<String> images;
  final List<String> tags;

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'] as List<dynamic>? ?? const [];
    final rawTags = json['tags'] as List<dynamic>? ?? const [];

    return ProductDetail(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? 'Untitled',
      description: (json['description'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'general',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPercentage: (json['discountPercentage'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      brand: (json['brand'] as String?) ?? '',
      availabilityStatus: (json['availabilityStatus'] as String?) ?? '',
      shippingInformation: (json['shippingInformation'] as String?) ?? '',
      warrantyInformation: (json['warrantyInformation'] as String?) ?? '',
      thumbnail: (json['thumbnail'] as String?) ?? '',
      images: rawImages.whereType<String>().toList(growable: false),
      tags: rawTags.whereType<String>().toList(growable: false),
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    category,
    price,
    discountPercentage,
    rating,
    stock,
    brand,
    availabilityStatus,
    shippingInformation,
    warrantyInformation,
    thumbnail,
    List.of(images),
    List.of(tags),
  ];
}
