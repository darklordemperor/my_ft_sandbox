import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';
import '../data/product_repository.dart';
import 'product_detail_page.dart';
import 'widgets/product_card.dart';

class ProductPage extends StatelessWidget {
  const ProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ProductBloc(context.read<ProductRepository>())
            ..add(const ProductsFetched()),
      child: const ProductView(),
    );
  }
}

class ProductView extends StatefulWidget {
  const ProductView({super.key});

  @override
  State<ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<ProductView> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    if (currentScroll >= maxScroll * 0.85) {
      context.read<ProductBloc>().add(const ProductsNextPageRequested());
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<ProductBloc>().add(ProductsSearchChanged(value));
    });
  }

  void _onClearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {});
    context.read<ProductBloc>().add(const ProductsSearchChanged(''));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DummyJSON Products')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search products (e.g. phone, laptop)...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: _onClearSearch,
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: BlocConsumer<ProductBloc, ProductState>(
              listenWhen: (previous, current) =>
                  current.errorMessage != null &&
                  current.errorMessage != previous.errorMessage &&
                  current.products.isNotEmpty,
              listener: (context, state) {
                final message = state.errorMessage;
                if (message != null) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(message)));
                }
              },
              builder: (context, state) {
                switch (state.status) {
                  case ProductStatus.initial:
                  case ProductStatus.loading:
                    return const Center(child: CircularProgressIndicator());
                  case ProductStatus.failure:
                    if (state.products.isEmpty) {
                      return _ErrorView(
                        message:
                            state.errorMessage ?? 'Failed to load products.',
                        onRetry: () => context.read<ProductBloc>().add(
                          const ProductsFetched(),
                        ),
                      );
                    }
                    return _buildProductList(context, state);
                  case ProductStatus.success:
                    if (state.products.isEmpty) {
                      return Center(
                        child: Text(
                          state.query.isEmpty
                              ? 'No products available.'
                              : 'No products found for "${state.query}".',
                        ),
                      );
                    }
                    return _buildProductList(context, state);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductList(BuildContext context, ProductState state) {
    final itemCount = state.products.length + (state.isLoadingMore ? 1 : 0);

    return RefreshIndicator(
      onRefresh: () async {
        final bloc = context.read<ProductBloc>();
        bloc.add(const ProductsRefreshed());
        await bloc.stream.firstWhere(
          (next) =>
              next.status == ProductStatus.success ||
              next.status == ProductStatus.failure ||
              next.errorMessage != null,
        );
      },
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          if (index >= state.products.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final product = state.products[index];
          return ProductCard(
            product: product,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProductDetailPage(
                    productId: product.id,
                    initialTitle: product.title,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
