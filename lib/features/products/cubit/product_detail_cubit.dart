import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/product_repository.dart';
import 'product_detail_state.dart';

class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit(this._productRepository)
    : super(const ProductDetailInitial());

  final ProductRepository _productRepository;

  Future<void> loadProduct(int productId) async {
    emit(const ProductDetailInProgress());
    try {
      final product = await _productRepository.fetchProductDetail(productId);
      emit(ProductDetailSuccess(product));
    } catch (error) {
      final message = error is ApiException
          ? error.message
          : 'Failed to load product details.';
      emit(ProductDetailFailure(message));
    }
  }
}
