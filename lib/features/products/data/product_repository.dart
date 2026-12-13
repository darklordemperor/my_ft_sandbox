import '../../../core/network/api_client.dart';
import 'models/product_detail_model.dart';
import 'models/product_model.dart';

class ProductRepository {
  ProductRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  static const String _selectedFields =
      'id,title,price,thumbnail,category,rating,stock';

  final ApiClient _apiClient;

  Future<ProductPage> fetchProducts({
    int limit = 20,
    int skip = 0,
    String query = '',
  }) async {
    final trimmedQuery = query.trim();
    final isSearch = trimmedQuery.isNotEmpty;
    final path = isSearch ? '/products/search' : '/products';

    final queryParameters = <String, dynamic>{
      'limit': limit,
      'skip': skip,
      'select': _selectedFields,
      if (isSearch) 'q': trimmedQuery,
    };

    final json = await _apiClient.getJson(
      path,
      queryParameters: queryParameters,
    );
    return ProductPage.fromJson(json);
  }

  Future<ProductDetail> fetchProductDetail(int id) async {
    final json = await _apiClient.getJson('/products/$id');
    return ProductDetail.fromJson(json);
  }
}
