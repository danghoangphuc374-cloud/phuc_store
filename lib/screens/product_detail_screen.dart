
import 'package:material_ui/material_ui.dart';
import '../models/product.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Chi tiết sản phẩm'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Card(
              color: Colors.white,
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: SizedBox(
                        height: 300,
                        child: product.image == null ||
                                product.image!.isEmpty
                            ? const Icon(
                                Icons.image_not_supported,
                                size: 100,
                              )
                            : Image.network(
                                product.image!,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) =>
                                    const Icon(
                                  Icons.broken_image,
                                  size: 100,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Text(
                      product.title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      product.price == null
                          ? 'Liên hệ'
                          : '${product.price!.toStringAsFixed(2)} đ',
                      style: const TextStyle(
                        fontSize: 22,
                        color: Colors.indigo,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Divider(height: 32),

                    const Text(
                      'Thông tin sản phẩm',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Danh mục: ${product.category ?? "Chưa phân loại"}',
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Mã sản phẩm: ${product.id}',
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Đánh giá: ${product.ratingRate?.toString() ?? "Chưa có"}'
                      ' (${product.ratingCount ?? 0} lượt)',
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Mô tả sản phẩm',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      product.description ??
                          'Chưa có mô tả cho sản phẩm này.',
                      style: const TextStyle(fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
