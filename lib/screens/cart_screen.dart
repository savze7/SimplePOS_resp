import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../services/hive_service.dart';
import '../services/notification_service.dart';

class CartScreen extends StatefulWidget {
  final String username;

  const CartScreen({super.key, required this.username});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<Map<String, dynamic>> _cartItems = [];

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  void _loadCart() {
    setState(() {
      _cartItems = HiveService.getCartItems(widget.username);
    });
  }

  String _formatRupiah(int price) {
    return 'Rp ${price.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}';
  }

  int _calculateTotal() {
    int total = 0;
    for (var item in _cartItems) {
      final price = item['price'] as int? ?? 0;
      final quantity = item['quantity'] as int? ?? 0;
      total += price * quantity;
    }
    return total;
  }

  void _updateQty(Map<String, dynamic> item, int delta) async {
    final int currentQty = item['quantity'] as int? ?? 0;
    final int newQty = currentQty + delta;
    final String productId = item['productId'] as String;

    if (newQty <= 0) {
      await HiveService.removeFromCart(widget.username, productId);
      NotificationService.showTopNotification(
        context,
        'Keranjang Belanja',
        'Item dihapus dari keranjang',
        isSuccess: false,
      );
    } else {
      await HiveService.addToCart(
        username: widget.username,
        productId: productId,
        name: item['name'] as String,
        quantity: newQty,
        thumbnail: item['thumbnail'] as String? ?? '',
        price: item['price'] as int? ?? 0,
      );
    }
    _loadCart();
  }

  void _removeItem(String productId) async {
    await HiveService.removeFromCart(widget.username, productId);
    _loadCart();

    if (!mounted) return;

    NotificationService.showTopNotification(
      context,
      'Keranjang Belanja',
      'Item berhasil dihapus dari keranjang',
      isSuccess: false,
    );
  }

  Widget _buildMockBarcode() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < 28; i++)
          Container(
            width: (i % 3 == 0) ? 3 : ((i % 5 == 0) ? 1 : 2),
            height: 35,
            color: i % 2 == 0 ? Colors.black : Colors.white,
          ),
      ],
    );
  }

  void _showReceiptDialog(BuildContext context, int grandTotal, int cashPaid) {
    final int change = cashPaid - grandTotal;
    final String formattedDate = DateTime.now().toString().substring(0, 16);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: Colors.grey[100],
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(20),
                        spreadRadius: 1,
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: Text(
                          'GAME POS CASHIER',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Center(
                        child: Text(
                          'Mrican Baru No. 28, Yogyakarta',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Center(
                        child: Text(
                          'Telp: (0274) 556789',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '--------------------------------------------',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Tgl: $formattedDate', style: const TextStyle(fontSize: 11)),
                          Text('Cashier: ${widget.username}', style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                      const Text(
                        '--------------------------------------------',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      // Items List
                      for (final item in _cartItems) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                item['name'] ?? '',
                                style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${item['quantity']}x',
                              style: const TextStyle(fontSize: 13),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              _formatRupiah((item['price'] as int? ?? 0) * (item['quantity'] as int? ?? 0)),
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                      ],
                      const SizedBox(height: 8),
                      const Text(
                        '--------------------------------------------',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Grand Total:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            _formatRupiah(grandTotal),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Tunai / Cash:', style: TextStyle(fontSize: 13)),
                          Text(_formatRupiah(cashPaid), style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Kembalian:',
                            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                          ),
                          Text(
                            _formatRupiah(change),
                            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        '============================',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Center(
                        child: Text(
                          'TERIMA KASIH',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                      const Center(
                        child: Text(
                          'Kupon game online aktif!',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(child: _buildMockBarcode()),
                      const SizedBox(height: 4),
                      const Center(
                        child: Text(
                          '*TOKO-GAMES-ONLINE*',
                          style: TextStyle(fontSize: 10, letterSpacing: 2),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Selesai / Cetak Struk'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                        onPressed: () {
                          // Clear cart items for this user only!
                          final box = HiveService.cartBox;
                          final userKeys = box.keys.where((k) => k.toString().startsWith('${widget.username}_')).toList();
                          for (var k in userKeys) {
                            box.delete(k);
                          }
                          Navigator.pop(dialogContext);
                          Navigator.pop(context); // back to main
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _checkout(BuildContext context) {
    final grandTotal = _calculateTotal();
    final cashController = TextEditingController();
    int cashAmount = 0;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final change = cashAmount - grandTotal;
            final isSufficient = cashAmount >= grandTotal;

            void updateCash(int val) {
              setDialogState(() {
                cashAmount = val;
                cashController.text = val.toString();
              });
            }

            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.payment, color: Colors.indigo),
                  SizedBox(width: 8),
                  Text('Proses Pembayaran'),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Belanja:',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          _formatRupiah(grandTotal),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: cashController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Uang Tunai / Cash (Rp)',
                        border: OutlineInputBorder(),
                        prefixText: 'Rp ',
                      ),
                      onChanged: (val) {
                        setDialogState(() {
                          cashAmount = int.tryParse(val) ?? 0;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    // Quick cash chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ActionChip(
                          label: const Text('Uang Pas'),
                          onPressed: () => updateCash(grandTotal),
                        ),
                        if (grandTotal < 100000)
                          ActionChip(
                            label: const Text('Rp 100.000'),
                            onPressed: () => updateCash(100000),
                          ),
                        if (grandTotal < 500000)
                          ActionChip(
                            label: const Text('Rp 500.000'),
                            onPressed: () => updateCash(500000),
                          ),
                        if (grandTotal > 0)
                          ActionChip(
                            label: Text(_formatRupiah(((grandTotal / 50000).ceil() * 50000))),
                            onPressed: () => updateCash(((grandTotal / 50000).ceil() * 50000)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kembalian:',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          change >= 0 ? _formatRupiah(change) : 'Belum Cukup',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: change >= 0 ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: !isSufficient
                      ? null
                      : () async {
                          // Save transaction history to Hive before clearing
                          final List<Map<String, dynamic>> itemsList = _cartItems.map((item) {
                            return {
                              'name': item['name'] as String,
                              'quantity': item['quantity'] as int,
                              'price': item['price'] as int,
                            };
                          }).toList();

                          await HiveService.addTransaction(
                            username: widget.username,
                            grandTotal: grandTotal,
                            cashPaid: cashAmount,
                            change: change,
                            items: itemsList,
                          );

                          // Close payment input dialog
                          Navigator.pop(dialogContext);

                          // Show receipt dialog
                          if (context.mounted) {
                            _showReceiptDialog(context, grandTotal, cashAmount);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Bayar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _calculateTotal();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Keranjang Belanja',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blue[400],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _cartItems.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Keranjang kosong',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _cartItems.length,
                    itemBuilder: (context, index) {
                      final item = _cartItems[index];
                      final price = item['price'] as int? ?? 0;
                      final qty = item['quantity'] as int? ?? 0;
                      final subtotal = price * qty;

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  item['thumbnail'] ?? '',
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 60,
                                      height: 60,
                                      color: Colors.grey[200],
                                      child: const Icon(Icons.image_not_supported),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['name'] ?? '',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_formatRupiah(price)} x $qty',
                                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Subtotal: ${_formatRupiah(subtotal)}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green[700],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                    onPressed: () => _updateQty(item, -1),
                                  ),
                                  Text(
                                    '$qty',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                                    onPressed: () => _updateQty(item, 1),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.indigo[50],
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withAlpha(51),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Pembayaran:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              _formatRupiah(total),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.payment),
                            label: const Text('Checkout / Bayar', style: TextStyle(fontSize: 16)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.indigo,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () => _checkout(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
