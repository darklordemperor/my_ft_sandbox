import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_ft_sandbox/core/network/api_exception.dart';
import 'package:my_ft_sandbox/features/products/bloc/product_bloc.dart';
import 'package:my_ft_sandbox/features/products/bloc/product_event.dart';
import 'package:my_ft_sandbox/features/products/bloc/product_state.dart';
import 'package:my_ft_sandbox/features/products/data/models/product_model.dart';
import 'package:my_ft_sandbox/features/products/data/product_repository.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  const sampleProductsPage1 = [
    Product(
      id: 1,
      title: 'iPhone 15',
      price: 999.0,
      thumbnail: '',
      category: 'smartphones',
      rating: 4.8,
      stock: 12,
    ),
    Product(
      id: 2,
      title: 'Galaxy S24',
      price: 899.0,
      thumbnail: '',
      category: 'smartphones',
      rating: 4.7,
      stock: 8,
    ),
  ];

  const sampleProductsPage2 = [
    Product(
      id: 3,
      title: 'Pixel 9',
      price: 799.0,
      thumbnail: '',
      category: 'smartphones',
      rating: 4.6,
      stock: 5,
    ),
  ];

  group('ProductBloc', () {
    late ProductRepository productRepository;
    late ProductBloc productBloc;

    setUp(() {
      productRepository = MockProductRepository();
      productBloc = ProductBloc(productRepository, pageSize: 2);
    });

    tearDown(() => productBloc.close());

    test('should start with initial ProductState', () {
      expect(productBloc.state, const ProductState());
    });

    blocTest<ProductBloc, ProductState>(
      'should emit [loading, success] when ProductsFetched succeeds',
      build: () {
        when(
          () => productRepository.fetchProducts(limit: 2, skip: 0, query: ''),
        ).thenAnswer(
          (_) async => const ProductPage(
            products: sampleProductsPage1,
            total: 3,
            skip: 0,
            limit: 2,
          ),
        );
        return productBloc;
      },
      act: (bloc) => bloc.add(const ProductsFetched()),
      expect: () => const [
        ProductState(status: ProductStatus.loading),
        ProductState(
          status: ProductStatus.success,
          products: sampleProductsPage1,
          skip: 2,
          hasReachedMax: false,
        ),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'should emit [loading, failure] when ProductsFetched throws ApiException',
      build: () {
        when(
          () => productRepository.fetchProducts(limit: 2, skip: 0, query: ''),
        ).thenThrow(const ApiException('No internet connection.'));
        return productBloc;
      },
      act: (bloc) => bloc.add(const ProductsFetched()),
      expect: () => const [
        ProductState(status: ProductStatus.loading),
        ProductState(
          status: ProductStatus.failure,
          errorMessage: 'No internet connection.',
        ),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'should append next page and mark hasReachedMax when ProductsNextPageRequested succeeds',
      seed: () => const ProductState(
        status: ProductStatus.success,
        products: sampleProductsPage1,
        skip: 2,
        hasReachedMax: false,
      ),
      build: () {
        when(
          () => productRepository.fetchProducts(limit: 2, skip: 2, query: ''),
        ).thenAnswer(
          (_) async => const ProductPage(
            products: sampleProductsPage2,
            total: 3,
            skip: 2,
            limit: 2,
          ),
        );
        return productBloc;
      },
      act: (bloc) => bloc.add(const ProductsNextPageRequested()),
      expect: () => [
        const ProductState(
          status: ProductStatus.success,
          products: sampleProductsPage1,
          skip: 2,
          hasReachedMax: false,
          isLoadingMore: true,
        ),
        const ProductState(
          status: ProductStatus.success,
          products: [...sampleProductsPage1, ...sampleProductsPage2],
          skip: 3,
          hasReachedMax: true,
          isLoadingMore: false,
        ),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'should keep existing products and set errorMessage when pagination fails',
      seed: () => const ProductState(
        status: ProductStatus.success,
        products: sampleProductsPage1,
        skip: 2,
        hasReachedMax: false,
      ),
      build: () {
        when(
          () => productRepository.fetchProducts(limit: 2, skip: 2, query: ''),
        ).thenThrow(const ApiException('Request timed out.'));
        return productBloc;
      },
      act: (bloc) => bloc.add(const ProductsNextPageRequested()),
      expect: () => const [
        ProductState(
          status: ProductStatus.success,
          products: sampleProductsPage1,
          skip: 2,
          hasReachedMax: false,
          isLoadingMore: true,
        ),
        ProductState(
          status: ProductStatus.success,
          products: sampleProductsPage1,
          skip: 2,
          hasReachedMax: false,
          isLoadingMore: false,
          errorMessage: 'Request timed out.',
        ),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'should ignore ProductsNextPageRequested when hasReachedMax is true',
      seed: () => const ProductState(
        status: ProductStatus.success,
        products: sampleProductsPage1,
        skip: 2,
        hasReachedMax: true,
      ),
      build: () => productBloc,
      act: (bloc) => bloc.add(const ProductsNextPageRequested()),
      expect: () => const <ProductState>[],
      verify: (_) {
        verifyNever(
          () => productRepository.fetchProducts(
            limit: any(named: 'limit'),
            skip: any(named: 'skip'),
            query: any(named: 'query'),
          ),
        );
      },
    );

    blocTest<ProductBloc, ProductState>(
      'should reset pagination and fetch filtered results on ProductsSearchChanged',
      build: () {
        when(
          () => productRepository.fetchProducts(
            limit: 2,
            skip: 0,
            query: 'phone',
          ),
        ).thenAnswer(
          (_) async => ProductPage(
            products: [sampleProductsPage1[0]],
            total: 1,
            skip: 0,
            limit: 2,
          ),
        );
        return productBloc;
      },
      act: (bloc) => bloc.add(const ProductsSearchChanged('  phone  ')),
      expect: () => [
        const ProductState(status: ProductStatus.loading, query: 'phone'),
        ProductState(
          status: ProductStatus.success,
          products: [sampleProductsPage1[0]],
          skip: 1,
          hasReachedMax: true,
          query: 'phone',
        ),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'should keep existing items during refresh and replace with fresh page on ProductsRefreshed',
      seed: () => const ProductState(
        status: ProductStatus.success,
        products: sampleProductsPage1,
        skip: 2,
        hasReachedMax: false,
      ),
      build: () {
        when(
          () => productRepository.fetchProducts(limit: 2, skip: 0, query: ''),
        ).thenAnswer(
          (_) async => const ProductPage(
            products: sampleProductsPage2,
            total: 1,
            skip: 0,
            limit: 2,
          ),
        );
        return productBloc;
      },
      act: (bloc) => bloc.add(const ProductsRefreshed()),
      expect: () => const [
        ProductState(
          status: ProductStatus.success,
          products: sampleProductsPage1,
          skip: 0,
          hasReachedMax: false,
        ),
        ProductState(
          status: ProductStatus.success,
          products: sampleProductsPage2,
          skip: 1,
          hasReachedMax: true,
        ),
      ],
    );
  });
}
