import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/product_repository.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc(this._productRepository, {this.pageSize = 20})
    : super(const ProductState()) {
    on<ProductsFetched>(_onProductsFetched);
    on<ProductsRefreshed>(_onProductsRefreshed);
    on<ProductsNextPageRequested>(_onProductsNextPageRequested);
    on<ProductsSearchChanged>(_onProductsSearchChanged);
  }

  final ProductRepository _productRepository;
  final int pageSize;

  Future<void> _onProductsFetched(
    ProductsFetched event,
    Emitter<ProductState> emit,
  ) async {
    await _loadFirstPage(emit, query: state.query);
  }

  Future<void> _onProductsRefreshed(
    ProductsRefreshed event,
    Emitter<ProductState> emit,
  ) async {
    await _loadFirstPage(emit, query: state.query, keepExistingOnLoading: true);
  }

  Future<void> _onProductsSearchChanged(
    ProductsSearchChanged event,
    Emitter<ProductState> emit,
  ) async {
    final normalizedQuery = event.query.trim();
    if (normalizedQuery == state.query && state.status == ProductStatus.success) {
      return;
    }
    await _loadFirstPage(emit, query: normalizedQuery);
  }

  Future<void> _onProductsNextPageRequested(
    ProductsNextPageRequested event,
    Emitter<ProductState> emit,
  ) async {
    if (state.hasReachedMax ||
        state.isLoadingMore ||
        state.status == ProductStatus.loading) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true, clearError: true));

    try {
      final page = await _productRepository.fetchProducts(
        limit: pageSize,
        skip: state.skip,
        query: state.query,
      );

      final updatedProducts = [...state.products, ...page.products];
      emit(
        state.copyWith(
          status: ProductStatus.success,
          products: updatedProducts,
          skip: updatedProducts.length,
          hasReachedMax: !page.hasMore || page.products.isEmpty,
          isLoadingMore: false,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          errorMessage: _formatError(error),
        ),
      );
    }
  }

  Future<void> _loadFirstPage(
    Emitter<ProductState> emit, {
    required String query,
    bool keepExistingOnLoading = false,
  }) async {
    emit(
      state.copyWith(
        status: keepExistingOnLoading && state.products.isNotEmpty
            ? state.status
            : ProductStatus.loading,
        products: keepExistingOnLoading ? state.products : const [],
        skip: 0,
        hasReachedMax: false,
        isLoadingMore: false,
        query: query,
        clearError: true,
      ),
    );

    try {
      final page = await _productRepository.fetchProducts(
        limit: pageSize,
        skip: 0,
        query: query,
      );

      emit(
        state.copyWith(
          status: ProductStatus.success,
          products: List.of(page.products),
          skip: page.products.length,
          hasReachedMax: !page.hasMore || page.products.isEmpty,
          isLoadingMore: false,
          query: query,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: keepExistingOnLoading && state.products.isNotEmpty
              ? state.status
              : ProductStatus.failure,
          isLoadingMore: false,
          errorMessage: _formatError(error),
        ),
      );
    }
  }

  String _formatError(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    return 'Something went wrong. Please try again.';
  }
}
