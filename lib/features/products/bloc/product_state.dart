import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../data/models/product_model.dart';

enum ProductStatus { initial, loading, success, failure }

@immutable
class ProductState extends Equatable {
  const ProductState({
    this.status = ProductStatus.initial,
    this.products = const [],
    this.skip = 0,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
    this.query = '',
    this.errorMessage,
  });

  final ProductStatus status;
  final List<Product> products;
  final int skip;
  final bool hasReachedMax;
  final bool isLoadingMore;
  final String query;
  final String? errorMessage;

  ProductState copyWith({
    ProductStatus? status,
    List<Product>? products,
    int? skip,
    bool? hasReachedMax,
    bool? isLoadingMore,
    String? query,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductState(
      status: status ?? this.status,
      products: products ?? this.products,
      skip: skip ?? this.skip,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      query: query ?? this.query,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    List.of(products),
    skip,
    hasReachedMax,
    isLoadingMore,
    query,
    errorMessage,
  ];
}
