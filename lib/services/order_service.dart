import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/menu_model.dart';
import '../providers/cart_provider.dart';

class OrderService {
  static Future<Map<String, dynamic>?> createOrder(CartProvider cart) async {
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/orders");

      final orderData = {
        "customer_name": "Maura",
        "total_price": cart.getTotalPrice(),
        "order_date": DateTime.now().toIso8601String(),
        "items": cart.items.entries.map((entry) {
          final menu = cart.getMenuById(entry.key);
          final qty = entry.value;
          if (menu == null) return null;
          return {
            "menu_id": menu.id,
            "quantity": qty,
            "price": menu.price,
            "subtotal": menu.price * qty,
          };
        }).where((e) => e != null).toList(),
      };

      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(orderData),
      );

      if (res.statusCode == 201 || res.statusCode == 200) {
        final data = jsonDecode(res.body);

        // 🔹 Pastikan nilai default aman kalau backend tidak mengirim data
        return {
          "id": data["id"] ?? DateTime.now().millisecondsSinceEpoch,
          "created_at": data["created_at"] ?? DateTime.now().toIso8601String(),
          "total_price": data["total_price"] ?? cart.getTotalPrice(),
        };
      } else {
        print("❌ Gagal kirim order: ${res.statusCode} - ${res.body}");
        return null;
      }
    } catch (e) {
      print("❌ Error createOrder: $e");
      return null;
    }
  }

  static Future<List<dynamic>> getOrders() async {
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/orders");
      final res = await http.get(url);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) {
          return data;
        } else if (data is Map && data.containsKey('orders')) {
          return data['orders'];
        }
      }
      print("⚠️ Gagal ambil data order: ${res.statusCode}");
      return [];
    } catch (e) {
      print("❌ Error ambil order: $e");
      return [];
    }
  }
}
