import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../models/product.dart'; // Add this import
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'hero_section.dart';
import 'category_filter.dart';
import 'product_card.dart';
import '../screens/search_screen.dart';
import '../screens/cart_screen.dart';

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  String _selectedCategory = 'Tous';
  List<Product> _products = []; // Change to List<Product>
  bool _loading = true;

  List<Product> get _filteredProducts {
    if (_selectedCategory == 'Tous') {
      return _products;
    }
    String normalize(String s) {
      final map = {
        'à': 'a',
        'á': 'a',
        'â': 'a',
        'ä': 'a',
        'ã': 'a',
        'å': 'a',
        'ç': 'c',
        'è': 'e',
        'é': 'e',
        'ê': 'e',
        'ë': 'e',
        'ì': 'i',
        'í': 'i',
        'î': 'i',
        'ï': 'i',
        'ò': 'o',
        'ó': 'o',
        'ô': 'o',
        'ö': 'o',
        'õ': 'o',
        'ù': 'u',
        'ú': 'u',
        'û': 'u',
        'ü': 'u',
        'ÿ': 'y',
        'ñ': 'n',
      };
      var out = s.toLowerCase();
      map.forEach((k, v) {
        out = out.replaceAll(k, v);
      });
      return out;
    }

    final normSelected = normalize(_selectedCategory);
    return _products
        .where((product) => normalize(product.category) == normSelected)
        .toList();
  }

  Future<void> _fetchProducts() async {
    setState(() {
      _loading = true;
    });
    try {
      final response = await http.get(
        Uri.parse('http://localhost:5000/api/products'),
      );

      print('Fetching products from: http://localhost:5000/api/products');
      print('Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        setState(() {
          _products = data.map((json) => Product.fromJson(json)).toList();
          _loading = false;
        });

        print('Products converted successfully: ${_products.length}');
      } else {
        setState(() {
          _loading = false;
        });
        print('Failed to load products: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      setState(() {
        _loading = false;
      });
      print('Error fetching products: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  void _navigateToSearchScreen(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const SearchScreen()));
  }

  void _navigateToCartScreen(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const CartScreen()));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF1A1A2E)),
      );
    }

    if (_products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun produit disponible',
              style: GoogleFonts.inter(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchProducts,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: const Color(0xFF1A1A2E),
          elevation: 0,
          pinned: true,
          expandedHeight: 120,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A1A2E), Color(0xFF0F3460)],
                ),
              ),
            ),
            titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
            title: Text(
              'LUXORA',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.search, color: Colors.white, size: 20),
              ),
              onPressed: () => _navigateToSearchScreen(context),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: Stack(
                children: [
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    onPressed: () => _navigateToCartScreen(context),
                  ),
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Consumer<CartProvider>(
                      builder: (_, cart, __) => cart.itemCount > 0
                          ? Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Color(0xFFE94560),
                                shape: BoxShape.circle,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 18,
                                minHeight: 18,
                              ),
                              child: Text(
                                cart.itemCount.toString(),
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            )
                          : const SizedBox(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
        SliverToBoxAdapter(
          child: CategoryFilter(
            selectedCategory: _selectedCategory,
            onCategorySelected: _onCategorySelected,
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.68,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final product = _filteredProducts[index];
              return ProductCard(product: product);
            }, childCount: _filteredProducts.length),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }
}
