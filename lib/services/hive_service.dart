import 'package:hive/hive.dart';

class HiveService {
  static Box get cartBox => Hive.box('cartBox');
  static Box get historyBox => Hive.box('historyBox');

  /// Menambahkan item ke cart
  /// Key: "{username}_{productId}"
  static Future<void> addToCart({
    required String username,
    required String productId,
    required String name,
    required int quantity,
    required String thumbnail,
    required int price,
  }) async {
    final key = '${username}_$productId';
    await cartBox.put(key, {
      'username': username,
      'productId': productId,
      'name': name,
      'quantity': quantity,
      'thumbnail': thumbnail,
      'price': price,
    });
  }

  /// Mengambil semua item cart berdasarkan username
  static List<Map<String, dynamic>> getCartItems(String username) {
    final List<Map<String, dynamic>> items = [];
    for (var key in cartBox.keys) {
      if (key.toString().startsWith('${username}_')) {
        final item = cartBox.get(key);
        if (item != null) {
          items.add(Map<String, dynamic>.from(item));
        }
      }
    }
    return items;
  }

  /// Menghapus item dari cart
  static Future<void> removeFromCart(String username, String productId) async {
    final key = '${username}_$productId';
    await cartBox.delete(key);
  }

  /// Menyimpan riwayat transaksi
  /// Key: "{username}_{timestamp}"
  static Future<void> addTransaction({
    required String username,
    required int grandTotal,
    required int cashPaid,
    required int change,
    required List<Map<String, dynamic>> items,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final key = '${username}_$timestamp';
    await historyBox.put(key, {
      'username': username,
      'timestamp': timestamp,
      'grandTotal': grandTotal,
      'cashPaid': cashPaid,
      'change': change,
      'items': items,
    });
  }

  /// Mengambil riwayat transaksi berdasarkan username
  static List<Map<String, dynamic>> getTransactions(String username) {
    final List<Map<String, dynamic>> list = [];
    for (var key in historyBox.keys) {
      if (key.toString().startsWith('${username}_')) {
        final item = historyBox.get(key);
        if (item != null) {
          list.add(Map<String, dynamic>.from(item));
        }
      }
    }
    // Urutkan transaksi berdasarkan tanggal terbaru (timestamp descending)
    list.sort((a, b) => (b['timestamp'] as int).compareTo(a['timestamp'] as int));
    return list;
  }
}
