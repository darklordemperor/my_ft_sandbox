import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/bloc/app_bloc_observer.dart';
import 'core/network/api_client.dart';
import 'features/products/data/product_repository.dart';
import 'features/products/view/product_page.dart';

void main() {
  Bloc.observer = const AppBlocObserver();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({this.productRepository, super.key});

  final ProductRepository? productRepository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ProductRepository>(
      create: (_) =>
          productRepository ?? ProductRepository(apiClient: ApiClient()),
      child: MaterialApp(
        title: 'my_ft_sandbox',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const ProductPage(),
      ),
    );
  }
}
