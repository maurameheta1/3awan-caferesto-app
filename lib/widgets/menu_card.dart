import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/menu_model.dart';
import '../providers/cart_provider.dart';
import '../screens/detail_screen.dart';

class MenuCard extends StatelessWidget {
  final Menu menu;
  const MenuCard({super.key, required this.menu});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        final qty = cart.getQuantity(menu.id);

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final imageHeight = width * 0.6; // ✅ tinggi gambar adaptif

            return Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF3E2C0), Color(0xFFD6B38A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.brown.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ☕ Gambar menu
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                    child: Image.network(
                      menu.imageUrl,
                      height: imageHeight,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: imageHeight,
                        color: Colors.brown.shade100,
                        child: const Center(
                          child: Icon(Icons.broken_image, color: Colors.brown),
                        ),
                      ),
                    ),
                  ),

                  // 📋 Nama & harga
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          menu.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: width * 0.07, // adaptif
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2B1208),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Rp ${menu.price.toStringAsFixed(0)}",
                          style: GoogleFonts.poppins(
                            fontSize: width * 0.055, // adaptif
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF5A3825),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // 🔹 Qty Control & Tombol Detail
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    child: Row(
                      children: [
                        // 🔹 Quantity Control
                        Container(
                          height: width * 0.18,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 236, 205, 172),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color:
                                    const Color(0xFF5A3825).withOpacity(0.2)),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove,
                                    color: Color(0xFF5A3825)),
                                iconSize: width * 0.05,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: qty > 0
                                    ? () => cart.removeItem(menu)
                                    : null,
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  qty.toString(),
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    fontSize: width * 0.05,
                                    color: const Color(0xFF2B1208),
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add,
                                    color: Color(0xFF5A3825)),
                                iconSize: width * 0.05,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => cart.addItem(menu),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        // 🔹 Tombol Detail
                        SizedBox(
                          width: width * 0.32,
                          height: width * 0.18,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailScreen(menu: menu),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF5A3825),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: EdgeInsets.zero,
                              elevation: 3,
                            ),
                            child: Text(
                              "Detail",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                fontSize: width * 0.045,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
