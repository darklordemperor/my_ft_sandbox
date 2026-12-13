import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

@immutable
sealed class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

final class ProductsFetched extends ProductEvent {
  const ProductsFetched();
}

final class ProductsRefreshed extends ProductEvent {
  const ProductsRefreshed();
}

final class ProductsNextPageRequested extends ProductEvent {
  const ProductsNextPageRequested();
}

final class ProductsSearchChanged extends ProductEvent {
  const ProductsSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}
