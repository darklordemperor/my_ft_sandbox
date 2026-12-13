import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_ft_sandbox/core/network/api_exception.dart';
import 'package:my_ft_sandbox/features/products/cubit/product_detail_cubit.dart';
import 'package:my_ft_sandbox/features/products/cubit/product_detail_state.dart';
import 'package:my_ft_sandbox/features/products/data/models/product_detail_model.dart';
import 'package:my_ft_sandbox/features/products/data/product_repository.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  const sampleDetail = ProductDetail(
    id: 1,
    title: 'iPhone 15',
    description: 'Latest flagship smartphone.',
    category: 'smartphones',
    price: 999.0,
    discountPercentage: 10.5,
    rating: 4.8,
    stock: 12,
    brand: 'Apple',
    availabilityStatus: 'In Stock',
    shippingInformation: 'Ships in 2 business days',
    warrantyInformation: '1 year warranty',
    thumbnail: '',
    images: [],
    tags: ['phone', 'apple'],
  );

  group('ProductDetailCubit', () {
    late ProductRepository productRepository;
    late ProductDetailCubit cubit;

    setUp(() {
      productRepository = MockProductRepository();
      cubit = ProductDetailCubit(productRepository);
    });

    tearDown(() => cubit.close());

    test('should start with ProductDetailInitial', () {
      expect(cubit.state, const ProductDetailInitial());
    });

    blocTest<ProductDetailCubit, ProductDetailState>(
      'should emit [ProductDetailInProgress, ProductDetailSuccess] when loadProduct succeeds',
      build: () {
        when(
          () => productRepository.fetchProductDetail(1),
        ).thenAnswer((_) async => sampleDetail);
        return cubit;
      },
      act: (cubit) => cubit.loadProduct(1),
      expect: () => const [
        ProductDetailInProgress(),
        ProductDetailSuccess(sampleDetail),
      ],
    );

    blocTest<ProductDetailCubit, ProductDetailState>(
      'should emit [ProductDetailInProgress, ProductDetailFailure] when loadProduct throws ApiException',
      build: () {
        when(
          () => productRepository.fetchProductDetail(999),
        ).thenThrow(const ApiException('Product not found.', statusCode: 404));
        return cubit;
      },
      act: (cubit) => cubit.loadProduct(999),
      expect: () => const [
        ProductDetailInProgress(),
        ProductDetailFailure('Product not found.'),
      ],
    );

    blocTest<ProductDetailCubit, ProductDetailState>(
      'should emit generic failure message on unexpected error',
      build: () {
        when(
          () => productRepository.fetchProductDetail(1),
        ).thenThrow(Exception('boom'));
        return cubit;
      },
      act: (cubit) => cubit.loadProduct(1),
      expect: () => const [
        ProductDetailInProgress(),
        ProductDetailFailure('Failed to load product details.'),
      ],
    );
  });
}
