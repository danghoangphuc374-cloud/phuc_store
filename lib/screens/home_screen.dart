
import 'checkout_screen.dart';
import 'package:material_ui/material_ui.dart';
import '../models/product.dart';
import '../services/supabase_service.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SupabaseService _service = SupabaseService();
  final TextEditingController _searchController =
      TextEditingController();

  late Future<List<Product>> _productsFuture;

  String searchText = '';
  int _selectedIndex = 0;

  // GIỎ HÀNG
  final Map<Product, int> _cart = {};

  static const Color primaryColor = Color(0xFF3949AB);
  static const Color backgroundColor = Color(0xFFF5F6FA);

  @override
  void initState() {
    super.initState();
    _productsFuture = _service.fetchProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // TẢI SẢN PHẨM
  void reloadProducts() {
    setState(() {
      _productsFuture = _service.fetchProducts();
    });
  }

  // TỔNG SỐ LƯỢNG SẢN PHẨM
  int get cartCount {
    return _cart.values.fold(0, (sum, quantity) => sum + quantity);
  }

  // TỔNG TIỀN
  double get cartTotal {
    double total = 0;

    _cart.forEach((product, quantity) {
      total += (product.price ?? 0) * quantity;
    });

    return total;
  }

  // THÊM VÀO GIỎ
  void addToCart(Product product) {
    setState(() {
      _cart[product] = (_cart[product] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã thêm ${product.title} vào giỏ hàng'),
        duration: const Duration(seconds: 1),
        backgroundColor: primaryColor,
      ),
    );
  }

  // TĂNG SỐ LƯỢNG
  void increaseQuantity(Product product) {
    setState(() {
      _cart[product] = (_cart[product] ?? 0) + 1;
    });
  }

  // GIẢM SỐ LƯỢNG
  void decreaseQuantity(Product product) {
    setState(() {
      final quantity = _cart[product] ?? 0;

      if (quantity <= 1) {
        _cart.remove(product);
      } else {
        _cart[product] = quantity - 1;
      }
    });
  }

  // XÓA SẢN PHẨM
  void removeProduct(Product product) {
    setState(() {
      _cart.remove(product);
    });
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'PHUC STORE',
      'Danh mục',
      'Giỏ hàng',
      'Tài khoản',
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          titles[_selectedIndex],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
        actions: [
          if (_selectedIndex == 0)
            IconButton(
              onPressed: reloadProducts,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),

      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomePage(),
          _buildPlaceholder(
            Icons.category_outlined,
            'Danh mục sản phẩm',
            'Danh mục sản phẩm sẽ được cập nhật.',
          ),
          _buildCartPage(),
          _buildPlaceholder(
            Icons.account_circle_outlined,
            'Tài khoản',
            'Thông tin tài khoản sẽ được cập nhật.',
          ),
        ],
      ),

      // THANH ĐIỀU HƯỚNG
      bottomNavigationBar: NavigationBar(
        height: 68,
        backgroundColor: Colors.white,
        elevation: 8,
        selectedIndex: _selectedIndex,
        indicatorColor: primaryColor.withValues(alpha: 0.12),
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: primaryColor),
            label: 'Trang chủ',
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view, color: primaryColor),
            label: 'Danh mục',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(
                Icons.shopping_cart,
                color: primaryColor,
              ),
            ),
            label: 'Giỏ hàng',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: primaryColor),
            label: 'Tài khoản',
          ),
        ],
      ),
    );
  }

  // TRANG CHỦ
  Widget _buildHomePage() {
    return SafeArea(
      child: Column(
        children: [
          // THANH TÌM KIẾM
          Container(
            color: primaryColor,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  searchText = value.toLowerCase().trim();
                });
              },
              decoration: InputDecoration(
                hintText: 'Tìm kiếm sản phẩm...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchText.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            searchText = '';
                          });
                        },
                        icon: const Icon(Icons.close),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // DANH SÁCH SẢN PHẨM
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: _productsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Không thể tải sản phẩm'),
                        ElevatedButton(
                          onPressed: reloadProducts,
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  );
                }

                final products = (snapshot.data ?? [])
                    .where((product) =>
                        product.title.toLowerCase().contains(searchText) ||
                        (product.category ?? '')
                            .toLowerCase()
                            .contains(searchText))
                    .toList();

                if (products.isEmpty) {
                  return const Center(
                    child: Text('Không tìm thấy sản phẩm'),
                  );
                }

                final width = MediaQuery.of(context).size.width;

                final columns = width < 600
                    ? 2
                    : width < 1000
                        ? 3
                        : 4;

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 14,
                    childAspectRatio: width < 600 ? 0.62 : 0.72,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];

                    return Card(
                      color: Colors.white,
                      elevation: 2,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailScreen(
                                product: product,
                              ),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                color: Colors.white,
                                child: product.image == null ||
                                        product.image!.isEmpty
                                    ? const Icon(
                                        Icons.image_not_supported,
                                        size: 45,
                                      )
                                    : Image.network(
                                        product.image!,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, _, _) =>
                                            const Icon(
                                          Icons.broken_image,
                                          size: 45,
                                        ),
                                      ),
                              ),
                            ),

                            Expanded(
                              flex: 4,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  10, 6, 10, 6,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.title,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      product.category ??
                                          'Chưa phân loại',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 3),

                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            product.price == null
                                                ? 'Liên hệ'
                                                : '${product.price!.toStringAsFixed(2)} đ',
                                            maxLines: 1,
                                            overflow:
                                                TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: primaryColor,
                                              fontWeight:
                                                  FontWeight.bold,
                                            ),
                                          ),
                                        ),

                                        // NÚT THÊM GIỎ HÀNG
                                        SizedBox(
                                          width: 32,
                                          height: 32,
                                          child: IconButton(
                                            padding: EdgeInsets.zero,
                                            tooltip: 'Thêm vào giỏ',
                                            onPressed: () =>
                                                addToCart(product),
                                            icon: const Icon(
                                              Icons.add_shopping_cart,
                                              color: primaryColor,
                                              size: 19,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // TRANG GIỎ HÀNG
  Widget _buildCartPage() {
    if (_cart.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: 90,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'Giỏ hàng đang trống',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Hãy khám phá và chọn sản phẩm nhé!',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _selectedIndex = 0;
                });
              },
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('Mua sắm ngay'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    final entries = _cart.entries.toList();

    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: entries.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final product = entries[index].key;
              final quantity = entries[index].value;

              return Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      // ẢNH SẢN PHẨM
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 85,
                          height: 85,
                          color: Colors.white,
                          child: product.image == null ||
                                  product.image!.isEmpty
                              ? const Icon(
                                  Icons.image_not_supported,
                                )
                              : Image.network(
                                  product.image!,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) =>
                                      const Icon(Icons.broken_image),
                                ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // THÔNG TIN SẢN PHẨM
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              product.price == null
                                  ? 'Liên hệ'
                                  : '${product.price!.toStringAsFixed(2)} đ',
                              style: const TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // TĂNG GIẢM SỐ LƯỢNG
                            Row(
                              children: [
                                _quantityButton(
                                  Icons.remove,
                                  () => decreaseQuantity(product),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    '$quantity',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                _quantityButton(
                                  Icons.add,
                                  () => increaseQuantity(product),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // XÓA
                      IconButton(
                        onPressed: () => removeProduct(product),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // TỔNG TIỀN VÀ ĐẶT HÀNG
        Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tổng số lượng:'),
                    Text(
                      '$cartCount sản phẩm',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tổng tiền:',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${cartTotal.toStringAsFixed(2)} đ',
                      style: const TextStyle(
                        fontSize: 19,
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      // MỞ TRANG THANH TOÁN
                      final ordered = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CheckoutScreen(
                            cart: Map<Product, int>.from(_cart),
                            total: cartTotal,
                          ),
                        ),
                      );

                      // CHỈ XÓA GIỎ HÀNG KHI ĐẶT HÀNG THÀNH CÔNG
                      if (ordered == true && mounted) {
                        setState(() {
                          _cart.clear();
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Đặt hàng thành công! Giỏ hàng đã được làm trống.',
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'TIẾN HÀNH ĐẶT HÀNG',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // NÚT TĂNG GIẢM
  Widget _quantityButton(
    IconData icon,
    VoidCallback onPressed,
  ) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 17),
      ),
    );
  }

  // TRANG ĐANG PHÁT TRIỂN
  Widget _buildPlaceholder(
    IconData icon,
    String title,
    String description,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 85,
            color: primaryColor.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
