import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_ft_sandbox/features/products/data/models/product_detail_model.dart';
import 'package:my_ft_sandbox/features/products/data/models/product_model.dart';
import 'package:my_ft_sandbox/features/products/data/product_repository.dart';
import 'package:my_ft_sandbox/main.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  testWidgets('renders fetched products and opens product detail on tap', (
    WidgetTester tester,
  ) async {
    final mockRepository = MockProductRepository();
    when(
      () => mockRepository.fetchProducts(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
        query: any(named: 'query'),
      ),
    ).thenAnswer(
      (_) async => const ProductPage(
        products: [
          Product(
            id: 1,
            title: 'Test Headphones',
            price: 149.99,
            thumbnail: '',
            category: 'audio',
            rating: 4.5,
            stock: 10,
          ),
        ],
        total: 1,
        skip: 0,
        limit: 20,
      ),
    );
    when(() => mockRepository.fetchProductDetail(1)).thenAnswer(
      (_) async => const ProductDetail(
        id: 1,
        title: 'Test Headphones',
        description: 'Studio-grade wireless headphones.',
        category: 'audio',
        price: 149.99,
        discountPercentage: 12.0,
        rating: 4.5,
        stock: 10,
        brand: 'SoundLab',
        availabilityStatus: 'In Stock',
        shippingInformation: 'Ships overnight',
        warrantyInformation: '2 year warranty',
        thumbnail: '',
        images: [],
        tags: ['wireless'],
      ),
    );

    await tester.pumpWidget(MyApp(productRepository: mockRepository));
    await tester.pumpAndSettle();

    expect(find.text('DummyJSON Products'), findsOneWidget);
    expect(find.text('Test Headphones'), findsOneWidget);
    expect(find.text('\$149.99'), findsOneWidget);

    await tester.tap(find.text('Test Headphones'));
    await tester.pumpAndSettle();

    expect(find.text('Studio-grade wireless headphones.'), findsOneWidget);
    expect(find.text('SoundLab'), findsOneWidget);
  });
}
