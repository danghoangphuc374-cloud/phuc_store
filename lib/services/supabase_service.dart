
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class SupabaseService {
  static const String _projectHost =
      'yedtruqujdzursznirpo.supabase.co';

  // Dan Publishable Key cua project Supabase moi vao day
  static const String _publishableKey =
      'sb_publishable_Ff9ZndhvEQEHSeGX-L0-Dg_Ryq4QJJK';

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
      headers: {
        'apikey': _publishableKey,
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Loi Supabase: ${response.statusCode} - ${response.body}',
      );
    }

    final List<dynamic> data = jsonDecode(response.body);

    return data.map((item) {
      return Product.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }
}
