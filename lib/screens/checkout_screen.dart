
import 'package:material_ui/material_ui.dart';
import '../models/product.dart';
import '../services/supabase_service.dart';

class CheckoutScreen extends StatefulWidget {
  final Map<Product, int> cart;
  final double total;

  const CheckoutScreen({
    super.key,
    required this.cart,
    required this.total,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _noteController = TextEditingController();

  final SupabaseService _service = SupabaseService();

  String paymentMethod = 'cod';
  bool isLoading = false;

  double get total => widget.total;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // XÁC NHẬN ĐẶT HÀNG
  Future<void> submitOrder() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Giỏ hàng đang trống.'),
        ),
      );
      return;
    }

    // Không cho đặt sản phẩm chưa có giá
    final hasInvalidPrice = widget.cart.keys.any(
      (product) => product.price == null || product.price! < 0,
    );

    if (hasInvalidPrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Có sản phẩm chưa có giá. Vui lòng kiểm tra giỏ hàng.',
          ),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final items = widget.cart.entries.map((entry) {
        final product = entry.key;

        return {
          'product_id': product.id,
          'product_name': product.title,
          'price': product.price!,
          'quantity': entry.value,
        };
      }).toList();

      final result = await _service.createOrder(
        customerName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        note: _noteController.text.trim(),
        paymentMethod: paymentMethod,
        items: items,
      );

      if (!mounted) return;

      if (result['success'] != true) {
        throw Exception('Không thể xác nhận đơn hàng.');
      }

      setState(() {
        isLoading = false;
      });

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 55,
            ),
            title: const Text('Đặt hàng thành công!'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Mã đơn hàng của bạn:'),
                const SizedBox(height: 8),
                SelectableText(
                  '${result['order_code']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Color(0xFF3949AB),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Tổng tiền: ${NumberFormatHelper.money(result['total_amount'])} đ',
                ),
                const SizedBox(height: 10),
                Text(
                  paymentMethod == 'cod'
                      ? 'Bạn thanh toán khi nhận hàng.'
                      : 'Vui lòng chờ hướng dẫn chuyển khoản từ cửa hàng.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Hoàn tất'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi đặt hàng: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  // Ô NHẬP THÔNG TIN
  Widget buildField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (value) {
          if (label == 'Ghi chú') return null;

          if (value == null || value.trim().isEmpty) {
            return 'Vui lòng nhập $label';
          }

          if (label == 'Số điện thoại' &&
              !RegExp(r'^[0-9]{9,11}$').hasMatch(value.trim())) {
            return 'Số điện thoại không hợp lệ';
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Xác nhận đặt hàng'),
        backgroundColor: const Color(0xFF3949AB),
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Thông tin giao hàng',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            buildField('Họ và tên', _nameController),

            buildField(
              'Số điện thoại',
              _phoneController,
              keyboardType: TextInputType.phone,
            ),

            buildField(
              'Địa chỉ',
              _addressController,
              maxLines: 2,
            ),

            buildField(
              'Ghi chú',
              _noteController,
              maxLines: 2,
              hint: 'Ghi chú cho người giao hàng...',
            ),

            const SizedBox(height: 10),

            const Text(
              'Phương thức thanh toán',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // NHÓM CHỌN PHƯƠNG THỨC THANH TOÁN
            RadioGroup<String>(
              groupValue: paymentMethod,

              // Callback luôn có giá trị, không truyền null
              onChanged: (String? value) {
                if (isLoading || value == null) {
                  return;
                }

                setState(() {
                  paymentMethod = value;
                });
              },

              child: Column(
                children: [
                  Card(
                    child: RadioListTile<String>(
                      value: 'cod',
                      title: const Text(
                        'Thanh toán khi nhận hàng',
                      ),
                      subtitle: const Text(
                        'COD - Trả tiền khi nhận hàng',
                      ),
                      secondary: const Icon(
                        Icons.local_shipping,
                        color: Color(0xFF3949AB),
                      ),
                    ),
                  ),

                  Card(
                    child: RadioListTile<String>(
                      value: 'bank',
                      title: const Text(
                        'Chuyển khoản ngân hàng',
                      ),
                      subtitle: const Text(
                        'Thanh toán qua ngân hàng',
                      ),
                      secondary: const Icon(
                        Icons.account_balance,
                        color: Color(0xFF3949AB),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (paymentMethod == 'bank')
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Thông tin ngân hàng sẽ được cửa hàng cung cấp sau khi xác nhận đơn hàng. Đơn hàng hiện được ghi nhận ở trạng thái chưa thanh toán.',
                ),
              ),

            const SizedBox(height: 20),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Tổng thanh toán',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${NumberFormatHelper.money(total)} đ',
                      style: const TextStyle(
                        color: Color(0xFF3949AB),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: isLoading ? null : submitOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3949AB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        'XÁC NHẬN ĐẶT HÀNG',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NumberFormatHelper {
  static String money(dynamic value) {
    final number = (value as num).toDouble();
    return number.toStringAsFixed(0);
  }
}
