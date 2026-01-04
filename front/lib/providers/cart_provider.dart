import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../utils/token_manager.dart'; // Add this import

class CartProvider with ChangeNotifier {
  List<CartItem> _items = [];
  bool _isLoading = false;
  String _error = '';
  Map<String, Product> _productCache = {}; // Cache for product details

  List<CartItem> get items => [..._items];
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get totalAmount => _items.fold(
    0.0,
    (sum, item) => sum + (item.product.price * item.quantity),
  );
  bool get isLoading => _isLoading;
  String get error => _error;

  // API URLs
  static const String cartUrl = 'http://localhost:5000/api/cart';
  static const String productsUrl = 'http://localhost:5000/api/products';
  static const String ordersUrl = 'http://localhost:5000/api/orders';

  // Get authorization headers
  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await TokenManager.getToken();
    final headers = {'Content-Type': 'application/json'};

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
      print('🔑 Using token for request: ${token.substring(0, 20)}...');
    } else {
      print('⚠️ No token found, sending request without authentication');
    }

    return headers;
  }

  // Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final token = await TokenManager.getToken();
    return token != null && token.isNotEmpty;
  }

  // Fetch cart from API and populate product details
  Future<void> fetchCart() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      print('📦 Fetching cart from API...');

      // Check if user is authenticated
      if (!await isAuthenticated()) {
        _error = 'Please login to view your cart';
        _isLoading = false;
        notifyListeners();
        return;
      }

      final headers = await _getAuthHeaders();
      final response = await http.get(Uri.parse(cartUrl), headers: headers);

      print('📦 Fetch cart response: ${response.statusCode}');
      print('📦 Fetch cart body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> cartData = jsonDecode(response.body);

        // Clear current items
        _items = [];

        // Process each cart item
        for (var item in cartData) {
          final productId = item['productId']?.toString();
          final quantity = (item['quantity'] ?? 1) as int;

          print(
            '📦 Processing cart item: productId=$productId, quantity=$quantity',
          );

          if (productId != null &&
              productId.isNotEmpty &&
              productId != 'null') {
            try {
              // Get product from cache or fetch from API
              Product? product = await _getProductById(productId);

              if (product != null) {
                _items.add(CartItem(product: product, quantity: quantity));
                print('✅ Added to cart: ${product.name} x$quantity');
              } else {
                print('❌ Product $productId not found');
              }
            } catch (e) {
              print('❌ Error loading product $productId: $e');
            }
          } else {
            print('⚠️ Skipping item with invalid productId: $productId');
          }
        }

        print('📦 Cart loaded with ${_items.length} items');
        _error = '';
      } else if (response.statusCode == 401) {
        _error = 'Session expired. Please login again.';
        print('❌ $_error');
      } else {
        _error = 'Failed to load cart (${response.statusCode})';
        print('❌ $_error');
      }
    } catch (e) {
      _error = 'Error: $e';
      print('❌ Fetch cart error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Helper: Get product by ID (with caching)
  Future<Product?> _getProductById(String productId) async {
    // Check cache first
    if (_productCache.containsKey(productId)) {
      print('📦 Using cached product: $productId');
      return _productCache[productId];
    }

    try {
      print('📦 Fetching product details for: $productId');
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('$productsUrl/$productId'),
        headers: headers,
      );

      print('📦 Product response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final productJson = jsonDecode(response.body);
        final product = Product.fromJson(productJson);

        // Cache the product
        _productCache[productId] = product;

        print('✅ Fetched product: ${product.name}');
        return product;
      } else {
        print('❌ Failed to fetch product $productId: ${response.statusCode}');
        print('❌ Response body: ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ Error fetching product $productId: $e');
      return null;
    }
  }

  // Add item to cart
  Future<void> addItem(Product product, {int quantity = 1}) async {
    try {
      print('🛒 Adding product to cart:');
      print('   Product ID: ${product.id}');
      print('   Product Name: ${product.name}');
      print('   Quantity: $quantity');

      // Check if user is authenticated
      if (!await isAuthenticated()) {
        print('❌ User not authenticated. Cannot add to cart.');
        throw Exception('Please login to add items to cart');
      }

      final headers = await _getAuthHeaders();
      final response = await http.post(
        Uri.parse(cartUrl),
        headers: headers,
        body: jsonEncode({'productId': product.id, 'quantity': quantity}),
      );

      print('🛒 Add to cart response: ${response.statusCode}');
      print('🛒 Add to cart body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Cache the product
        _productCache[product.id] = product;

        // Refresh cart from API
        await fetchCart();

        print('✅ Successfully added ${product.name} x$quantity to cart');
      } else if (response.statusCode == 401) {
        print('❌ Unauthorized - Token expired or invalid');
        throw Exception('Session expired. Please login again.');
      } else {
        final errorData = jsonDecode(response.body);
        final errorMsg =
            errorData['message'] ??
            errorData['error'] ??
            'Failed to add item (${response.statusCode})';
        print('❌ $errorMsg');
        throw Exception(errorMsg);
      }
    } catch (e) {
      print('❌ Add to cart error: $e');
      rethrow;
    }
  }

  // Remove item from cart
  Future<void> removeItem(String productId) async {
    try {
      print('🗑️ Removing product from cart: $productId');

      // Check if user is authenticated
      if (!await isAuthenticated()) {
        print('❌ User not authenticated. Cannot remove from cart.');
        throw Exception('Please login to modify cart');
      }

      final headers = await _getAuthHeaders();
      final response = await http.delete(
        Uri.parse('$cartUrl/$productId'),
        headers: headers,
      );

      print('🗑️ Remove from cart response: ${response.statusCode}');
      print('🗑️ Remove from cart body: ${response.body}');

      if (response.statusCode == 200) {
        // Refresh cart from API
        await fetchCart();
        print('✅ Successfully removed product $productId from cart');
      } else if (response.statusCode == 401) {
        print('❌ Unauthorized - Token expired or invalid');
        throw Exception('Session expired. Please login again.');
      } else {
        final errorData = jsonDecode(response.body);
        final errorMsg =
            errorData['message'] ??
            errorData['error'] ??
            'Failed to remove item (${response.statusCode})';
        print('❌ $errorMsg');
        throw Exception(errorMsg);
      }
    } catch (e) {
      print('❌ Remove from cart error: $e');
      rethrow;
    }
  }

  // Update item quantity
  Future<void> updateQuantity(String productId, int newQuantity) async {
    try {
      print('📊 Updating quantity for product: $productId to $newQuantity');

      if (newQuantity <= 0) {
        await removeItem(productId);
        return;
      }

      // Check if user is authenticated
      if (!await isAuthenticated()) {
        print('❌ User not authenticated. Cannot update cart.');
        throw Exception('Please login to modify cart');
      }

      final headers = await _getAuthHeaders();
      final response = await http.put(
        Uri.parse('$cartUrl/$productId'),
        headers: headers,
        body: jsonEncode({'quantity': newQuantity}),
      );

      print('📊 Update quantity response: ${response.statusCode}');
      print('📊 Update quantity body: ${response.body}');

      if (response.statusCode == 200) {
        // Refresh cart from API
        await fetchCart();
        print('✅ Successfully updated quantity for product $productId');
      } else if (response.statusCode == 401) {
        print('❌ Unauthorized - Token expired or invalid');
        throw Exception('Session expired. Please login again.');
      } else {
        final errorData = jsonDecode(response.body);
        final errorMsg =
            errorData['message'] ??
            errorData['error'] ??
            'Failed to update quantity (${response.statusCode})';
        print('❌ $errorMsg');
        throw Exception(errorMsg);
      }
    } catch (e) {
      print('❌ Update quantity error: $e');
      rethrow;
    }
  }

  // Clear entire cart
  Future<void> clearCart() async {
    try {
      print('🧹 Clearing cart...');

      // Check if user is authenticated
      if (!await isAuthenticated()) {
        print('❌ User not authenticated. Cannot clear cart.');
        throw Exception('Please login to clear cart');
      }

      final headers = await _getAuthHeaders();
      final response = await http.delete(Uri.parse(cartUrl), headers: headers);

      print('🧹 Clear cart response: ${response.statusCode}');
      print('🧹 Clear cart body: ${response.body}');

      if (response.statusCode == 200) {
        _items.clear();
        notifyListeners();
        print('✅ Cart cleared successfully');
      } else if (response.statusCode == 401) {
        print('❌ Unauthorized - Token expired or invalid');
        throw Exception('Session expired. Please login again.');
      } else {
        final errorData = jsonDecode(response.body);
        final errorMsg =
            errorData['message'] ??
            errorData['error'] ??
            'Failed to clear cart (${response.statusCode})';
        print('❌ $errorMsg');
        throw Exception(errorMsg);
      }
    } catch (e) {
      print('❌ Clear cart error: $e');
      rethrow;
    }
  }

  // Place an order (send cart items + shipping info to backend)
  Future<void> placeOrder(Map<String, dynamic> shippingAddress) async {
    try {
      print('🧾 Placing order with shipping: $shippingAddress');

      if (!await isAuthenticated()) {
        throw Exception('Please login to place an order');
      }

      final headers = await _getAuthHeaders();

      final itemsPayload = _items
          .map((it) => {'productId': it.product.id, 'quantity': it.quantity})
          .toList();

      final body = jsonEncode({
        'items': itemsPayload,
        'total': totalAmount,
        'shippingAddress': shippingAddress,
      });

      final response = await http.post(
        Uri.parse(ordersUrl),
        headers: headers,
        body: body,
      );
      print('🧾 Place order response: ${response.statusCode}');
      print('🧾 Place order body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        // Clear cart after successful order
        await clearCart();
      } else if (response.statusCode == 401) {
        throw Exception('Session expired. Please login again.');
      } else {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to place order');
      }
    } catch (e) {
      print('❌ Place order error: $e');
      rethrow;
    }
  }

  // Preload products to cache (call this from home screen)
  void preloadProducts(List<Product> products) {
    for (var product in products) {
      _productCache[product.id] = product;
    }
    print('📦 Preloaded ${products.length} products to cache');
  }

  // Get item by product ID
  CartItem? getItemByProductId(String productId) {
    try {
      return _items.firstWhere((item) => item.product.id == productId);
    } catch (e) {
      return null;
    }
  }

  // Check if product is in cart
  bool isProductInCart(String productId) {
    return _items.any((item) => item.product.id == productId);
  }

  // Clear error
  void clearError() {
    _error = '';
    notifyListeners();
  }
}

// CartItem class
class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, required this.quantity});

  double get totalPrice => product.price * quantity;
}
