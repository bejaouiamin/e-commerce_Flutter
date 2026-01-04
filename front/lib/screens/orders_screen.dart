import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utils/token_manager.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool _loading = true;
  String _error = '';
  List<dynamic> _orders = [];

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    final token = await TokenManager.getToken();
    if (token == null) {
      setState(() {
        _error = 'Not authenticated';
        _loading = false;
      });
      return;
    }

    try {
      final url = Uri.parse('http://localhost:5000/api/orders');
      final res = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _orders = data is Map
              ? (data['orders'] ?? [])
              : (data is List ? data : []);
        });
      } else {
        setState(() {
          _error = 'Failed to load orders (${res.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Mes commandes',
          style: GoogleFonts.playfairDisplay(
            color: Colors.brown[800],
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error.isNotEmpty
            ? Center(
                child: Text(
                  _error,
                  style: GoogleFonts.inter(color: Colors.red),
                ),
              )
            : _orders.isEmpty
            ? Center(
                child: Text(
                  'Aucune commande trouvée',
                  style: GoogleFonts.inter(),
                ),
              )
            : RefreshIndicator(
                onRefresh: _fetchOrders,
                child: ListView.builder(
                  itemCount: _orders.length,
                  itemBuilder: (context, index) {
                    final order = _orders[index];
                    final id = order['_id'] ?? order['id'] ?? '';
                    final status = order['status'] ?? '';
                    final total = order['total'] != null
                        ? order['total'].toString()
                        : '';
                    final createdAt =
                        order['createdAt'] ?? order['created_at'] ?? '';
                    final items = order['items'] ?? [];

                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Commande #${id.toString().substring(0, 8)}',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  status.toString(),
                                  style: GoogleFonts.inter(
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (createdAt.toString().isNotEmpty)
                              Text(
                                'Date: ${createdAt.toString()}',
                                style: GoogleFonts.inter(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            const SizedBox(height: 8),
                            Text(
                              'Total: ${total} €',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                                color: Colors.brown,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Articles:',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ...List<Widget>.from(
                              (items as List).map((it) {
                                final name = (it is Map)
                                    ? (it['name'] ??
                                          it['product']?['name'] ??
                                          '')
                                    : it.toString();
                                final qty = (it is Map)
                                    ? (it['quantity'] ?? it['qty'] ?? 1)
                                    : '';
                                final price = (it is Map)
                                    ? (it['price'] ?? '')
                                    : '';
                                final displayName =
                                    (name != null && name.toString().isNotEmpty)
                                    ? name.toString()
                                    : ((it is Map && it['productId'] != null)
                                          ? it['productId'].toString()
                                          : 'Item');
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4.0),
                                  child: Text(
                                    '- $displayName  × ${qty}  ${price != '' ? '— ${price} €' : ''}',
                                    style: GoogleFonts.inter(
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
