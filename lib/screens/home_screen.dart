import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/menu_model.dart';
import '../providers/cart_provider.dart';
import '../widgets/menu_card.dart';
import 'detail_screen.dart';
import 'cart_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onGoToCart;
  const HomeScreen({super.key, this.onGoToCart});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Menu>> _menus;
  final apiService = ApiService();
  String selectedCategory = "Semua";
  String searchQuery = "";

  final PageController _pageController = PageController();
  int _currentBanner = 0;
  final List<String> _banners = [
    "assets/Banner1.jpg",
    "assets/Banner2.jpg",
    "assets/Banner3.jpg",
  ];

  Timer? _bannerTimer;

  @override
  void initState() {
    super.initState();
    _menus = apiService.fetchMenus();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_banners.isEmpty || !_pageController.hasClients) return;
      int nextPage = (_currentBanner + 1) % _banners.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      setState(() => _currentBanner = nextPage);
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFEED9C4), // ☕ Warm latte base
      body: SafeArea(
        child: FutureBuilder<List<Menu>>(
          future: _menus,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: Colors.brown));
            }
            if (snapshot.hasError) {
              return Center(
                  child: Text("Error: ${snapshot.error}",
                      style: const TextStyle(color: Colors.brown)));
            }

            final menus = snapshot.data ?? [];
            cart.setMenus(menus);

            final filteredMenus = menus.where((m) {
              final matchCategory = selectedCategory == "Semua" ||
                  m.category.toLowerCase() == selectedCategory.toLowerCase();
              final matchSearch =
                  m.name.toLowerCase().contains(searchQuery.toLowerCase());
              return matchCategory && matchSearch;
            }).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ☕ HEADER
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.only(left: 20, right: 20, top: 24, bottom: 16),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF8B5E3C), Color(0xFF5A3825)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "3Awan Cafe & Resto ☕",
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          color: const Color(0xFFFFF4E9),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 🔍 Search bar & cart icon
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF3E6),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  )
                                ],
                              ),
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: "Cari menu favorit...",
                                  hintStyle: GoogleFonts.poppins(
                                    color: Colors.brown[400],
                                    fontSize: 14,
                                  ),
                                  prefixIcon: const Icon(Icons.search,
                                      color: Colors.brown),
                                  border: InputBorder.none,
                                  contentPadding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                ),
                                onChanged: (v) =>
                                    setState(() => searchQuery = v),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Stack(
                            alignment: Alignment.topRight,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF3E6),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    )
                                  ],
                                ),
                                child: IconButton(
                                  icon: const Icon(Icons.shopping_cart_rounded,
                                      color: Color(0xFF5A3825)),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CartScreen(
                                          onBackToHome: () =>
                                              Navigator.pop(context),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              if (cart.items.isNotEmpty)
                                Positioned(
                                  right: 6,
                                  top: 6,
                                  child: CircleAvatar(
                                    radius: 8,
                                    backgroundColor: Colors.redAccent,
                                    child: Text(
                                      cart.items.length.toString(),
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 10),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 🍽️ KATEGORI
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: ["Semua", "Makanan", "Coffe","Non-Coffe"].map((cat) {
                        final active = cat == selectedCategory;
                        return GestureDetector(
                          onTap: () => setState(() => selectedCategory = cat),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: active
                                  ? const Color(0xFF8B5E3C)
                                  : const Color(0xFFF2E0C9),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 3,
                                  offset: const Offset(0, 2),
                                )
                              ],
                            ),
                            child: Center(
                              child: Text(
                                cat,
                                style: GoogleFonts.poppins(
                                  color: active
                                      ? const Color(0xFFFFF4E9)
                                      : const Color(0xFF5A3825),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                // 🖼️ Banner
                SizedBox(
                  height: 160,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _banners.length,
                    onPageChanged: (index) =>
                        setState(() => _currentBanner = index),
                    itemBuilder: (context, index) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          image: DecorationImage(
                            image: AssetImage(_banners[index]),
                            fit: BoxFit.cover,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 6,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),

                // 🔘 Dots indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _banners.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: _currentBanner == index ? 18 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: _currentBanner == index
                            ? const Color(0xFF8B5E3C)
                            : Colors.brown[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 🧁 Menu section
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFFECD7B5),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(26),
                        topRight: Radius.circular(26),
                      ),
                    ),
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.72, // ⚡ fleksibel tergantung tinggi layar
                      ),
                      itemCount: filteredMenus.length,
                      itemBuilder: (context, i) {
                        final menu = filteredMenus[i];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => DetailScreen(menu: menu)),
                            );
                          },
                          child: MenuCard(menu: menu),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
