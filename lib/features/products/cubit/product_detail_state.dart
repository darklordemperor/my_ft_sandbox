import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../data/models/product_detail_model.dart';

@immutable
sealed class ProductDetailState extends Equatable {
  const ProductDetailState();

  @override
  List<Object?> get props => [];
}

final class ProductDetailInitial extends ProductDetailState {
  const ProductDetailInitial();
}

final class ProductDetailInProgress extends ProductDetailState {
  const ProductDetailInProgress();
}

final class ProductDetailSuccess extends ProductDetailState {
  const ProductDetailSuccess(this.product);

  final ProductDetail product;

  @override
  List<Object?> get props => [product];
}

final class ProductDetailFailure extends ProductDetailState {
  const ProductDetailFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
