import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/menu_model.dart';
import '../providers/cart_provider.dart';
import 'cart_screen.dart';

class DetailScreen extends StatefulWidget {
  final Menu menu;
  final VoidCallback? onGoToCart;
  const DetailScreen({super.key, required this.menu, this.onGoToCart});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  bool _showBubble = false;
  int selectedQty = 0; // jumlah sementara sebelum ditambahkan ke cart

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _offsetAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(1.5, -3),
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    ));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final cart = Provider.of<CartProvider>(context);
    selectedQty = cart.getQuantity(widget.menu.id);
  }

  void _playBubbleAnimation() {
    setState(() => _showBubble = true);
    _controller.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 600),
        () => setState(() => _showBubble = false));
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final totalItems = cart.items.values.fold<int>(0, (sum, q) => sum + q);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF3E2C0), Color(0xFFD6B38A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🔙 AppBar Custom
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new,
                              color: Color(0xFF5A3825)),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.shopping_cart_rounded,
                                  color: Color(0xFF5A3825), size: 26),
                              onPressed: () {
                                if (widget.onGoToCart != null) {
                                  Navigator.pop(context);
                                  widget.onGoToCart!();
                                } else {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const CartScreen()),
                                  );
                                }
                              },
                            ),
                            if (totalItems > 0)
                              Positioned(
                                right: 6,
                                top: 6,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    totalItems.toString(),
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 10),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),

                    // ☕ Gambar Produk
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        widget.menu.imageUrl,
                        height: 250,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 📋 Nama & Deskripsi
                    Text(
                      widget.menu.name,
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF2B1208),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.menu.description ?? "",
                      style: GoogleFonts.poppins(
                        color: Colors.brown[700],
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 💰 Harga
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6EBDD),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.brown.withOpacity(0.15),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        "Rp ${widget.menu.price.toStringAsFixed(0)}",
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          color: const Color(0xFF5A3825),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ➕➖ & Add to Cart
                    Row(
                      children: [
                        // 🔹 Quantity Control
                        Container(
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 236, 205, 172),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline,
                                    color: Color(0xFF5A3825)),
                                onPressed: selectedQty > 0
                                    ? () => setState(() => selectedQty--)
                                    : null,
                              ),
                              Text(
                                selectedQty.toString(),
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: const Color(0xFF2B1208),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline,
                                    color: Color(0xFF5A3825)),
                                onPressed: () =>
                                    setState(() => selectedQty++),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: selectedQty == 0
                              ? null
                              : () {
                                  // 🔹 Masukkan ke keranjang SEKARANG
                                  cart.setQuantity(widget.menu, selectedQty);
                                  _playBubbleAnimation();

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          '${widget.menu.name} x$selectedQty ditambahkan ☕'),
                                      duration: const Duration(seconds: 1),
                                      backgroundColor: Colors.brown[400],
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.shopping_cart_outlined),
                          label: const Text("Tambah ke Keranjang"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF5A3825),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),

              // ☕ Animasi Bubble
              if (_showBubble)
                Positioned(
                  bottom: 100,
                  left: MediaQuery.of(context).size.width / 2 - 25,
                  child: SlideTransition(
                    position: _offsetAnimation,
                    child: Icon(Icons.local_cafe_rounded,
                        color: Colors.brown[400], size: 36),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
