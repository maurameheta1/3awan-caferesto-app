import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/order_service.dart';
import 'order_success_screen.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback? onBackToHome;
  const CartScreen({super.key, this.onBackToHome});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final items = cart.items;
    final total = cart.getTotalPrice();

    return Scaffold(
      backgroundColor: const Color(0xFFEED9C4),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF5A3825), Color(0xFF2B1208)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Text(
          "Your Cart",
          style: GoogleFonts.poppins(
            color: const Color(0xFFF8F1E9),
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          // 🔹 Tombol back kembali ke Home dengan nav bar tetap
          onPressed: () {
            if (onBackToHome != null) {
              onBackToHome!();
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SafeArea(
        child: items.isEmpty
            ? Center(
                child: Text(
                  "Your cart is empty ☕",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: const Color(0xFF5A3825),
                  ),
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🔹 Daftar item keranjang
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final entry = items.entries.toList()[index];
                          final menu = cart.getMenuById(entry.key);
                          final qty = entry.value;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.brown.withOpacity(0.15),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  menu?.imageUrl ?? "",
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    width: 60,
                                    height: 60,
                                    color: Colors.brown[100],
                                    child: const Icon(Icons.coffee_rounded,
                                        color: Colors.brown),
                                  ),
                                ),
                              ),
                              title: Text(
                                menu?.name ?? "",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2B1208),
                                ),
                              ),
                              subtitle: Text(
                                "Rp ${menu?.price.toStringAsFixed(0)} x $qty",
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.grey[700],
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline,
                                        color: Color(0xFF5A3825)),
                                    onPressed: () => cart.removeItem(menu!),
                                  ),
                                  Text(
                                    qty.toString(),
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF2B1208),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline,
                                        color: Color(0xFF5A3825)),
                                    onPressed: () => cart.addItem(menu!),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 🔹 Total harga
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F1E9),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.brown.withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Total:",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: const Color(0xFF2B1208),
                            ),
                          ),
                          Text(
                            "Rp ${total.toStringAsFixed(0)}",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: const Color(0xFFC28C5C),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // 🔘 Tombol "Pesan Sekarang"
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          backgroundColor: const Color(0xFF5A3825),
                        ),
                        onPressed: () async {
                          final totalPrice = cart.getTotalPrice();
                          final orderData =
                              await OrderService.createOrder(cart);

                          if (orderData != null) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => OrderSuccessScreen(
                                  orderId: orderData["id"].toString(),
                                  totalPrice: totalPrice,
                                  createdAt: orderData["created_at"],
                                  items: cart.items.entries.map((entry) {
                                    final menu = cart.getMenuById(entry.key);
                                    return {
                                      "name": menu?.name ?? "Unknown",
                                      "qty": entry.value,
                                      "price": menu?.price ?? 0.0,
                                    };
                                  }).toList(),
                                ),
                              ),
                            );
                            cart.clear();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Gagal mengirim pesanan 😢"),
                              ),
                            );
                          }
                        },
                        child: Text(
                          "Pesan Sekarang",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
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
    );
  }
}
