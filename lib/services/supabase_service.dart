
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class SupabaseService {
  static const String _projectHost =
      'yedtruqujdzursznirpo.supabase.co';

  // Publishable key của Supabase
  static const String _publishableKey =
      'sb_publishable_Ff9ZndhvEQEHSeGX-L0-Dg_Ryq4QJJK';

  Map<String, String> get _headers => {
        'apikey': _publishableKey,
        'Authorization': 'Bearer $_publishableKey',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // TẢI DANH SÁCH SẢN PHẨM
  Future<List<Product>> fetchProducts() async {
    final uri = Uri.https(
      _projectHost,
      '/rest/v1/product1',
      {
        'select': '*',
        'order': 'id.asc',
      },
    );

    final response = await http.get(
      uri,
      headers: _headers,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Lỗi tải sản phẩm: ${response.statusCode} - ${response.body}',
      );
    }

    final List<dynamic> data = jsonDecode(response.body);

    return data.map((item) {
      return Product.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  // TẠO ĐƠN HÀNG
  Future<Map<String, dynamic>> createOrder({
    required String customerName,
    required String phone,
    required String address,
    required String note,
    required String paymentMethod,
    required List<Map<String, dynamic>> items,
  }) async {
    if (items.isEmpty) {
      throw Exception('Giỏ hàng không có sản phẩm.');
    }

    // Tạo mã đơn hàng
    final orderCode =
        'PHUC${DateTime.now().millisecondsSinceEpoch}';

    // Tính tổng tiền từ danh sách sản phẩm gửi lên
    double totalAmount = 0;

    for (final item in items) {
      final price = (item['price'] as num).toDouble();
      final quantity = (item['quantity'] as num).toInt();

      totalAmount += price * quantity;
    }

    // LƯU THÔNG TIN ĐƠN HÀNG
    final orderUri = Uri.https(
      _projectHost,
      '/rest/v1/orders',
    );

    final orderResponse = await http.post(
      orderUri,
      headers: {
        ..._headers,
        'Prefer': 'return=representation',
      },
      body: jsonEncode({
        'order_code': orderCode,
        'customer_name': customerName,
        'phone': phone,
        'address': address,
        'note': note,
        'payment_method': paymentMethod,
        'payment_status': 'unpaid',
        'order_status': 'pending',
        'total_amount': totalAmount,
      }),
    );

    if (orderResponse.statusCode != 201 &&
        orderResponse.statusCode != 200) {
      throw Exception(
        'Lỗi lưu đơn hàng: ${orderResponse.statusCode} - '
        '${orderResponse.body}',
      );
    }

    final List<dynamic> orderData =
        jsonDecode(orderResponse.body);

    if (orderData.isEmpty) {
      throw Exception('Không nhận được thông tin đơn hàng.');
    }

    final orderId = orderData[0]['id'];

    // LƯU CHI TIẾT SẢN PHẨM TRONG ĐƠN
    final orderItems = items.map((item) {
      final price = (item['price'] as num).toDouble();
      final quantity = (item['quantity'] as num).toInt();

      return {
        'order_id': orderId,
        'product_id': item['product_id'],
        'product_name': item['product_name'],
        'price': price,
        'quantity': quantity,
        'subtotal': price * quantity,
      };
    }).toList();

    final itemsUri = Uri.https(
      _projectHost,
      '/rest/v1/order_items',
    );

    final itemsResponse = await http.post(
      itemsUri,
      headers: {
        ..._headers,
        'Prefer': 'return=minimal',
      },
      body: jsonEncode(orderItems),
    );

    if (itemsResponse.statusCode != 201 &&
        itemsResponse.statusCode != 200) {
      throw Exception(
        'Đơn hàng đã được tạo nhưng lưu chi tiết sản phẩm thất bại: '
        '${itemsResponse.statusCode} - ${itemsResponse.body}',
      );
    }

    return {
      'success': true,
      'order_id': orderId,
      'order_code': orderCode,
      'total_amount': totalAmount,
    };
  }
}
