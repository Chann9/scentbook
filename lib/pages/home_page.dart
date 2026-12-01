import 'package:flutter/material.dart';
import '../models/perfume_model.dart';
import '../services/perfume_api_service.dart';
import '../services/favorite_store.dart';
import '../widgets/perfume_card.dart';
import 'detail_page.dart';
import 'favorite_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PerfumeApiService api = PerfumeApiService();
  final TextEditingController searchController = TextEditingController();
  final GlobalKey collectionKey = GlobalKey();

  List<PerfumeModel> perfumes = [];

  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';

  static const Color backgroundColor = Color(0xFFF8F5F0);
  static const Color goldColor = Color(0xFFAD8954);
  static const Color darkColor = Color(0xFF35241D);

  @override
  void initState() {
    super.initState();
    loadPerfumes();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Mengambil data parfum dari API
  Future<void> loadPerfumes() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await api.getPerfumes();

      if (!mounted) return;

      setState(() {
        perfumes = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Gagal mengambil data parfum.';
        isLoading = false;
      });
    }
  }

  // pencarian nama parfum
  List<PerfumeModel> get filteredPerfumes {
    if (searchQuery.trim().isEmpty) {
      return perfumes;
    }

    final query = searchQuery.toLowerCase();

    return perfumes.where((perfume) {
      return perfume.title.toLowerCase().contains(query) ||
          perfume.brand.toLowerCase().contains(query);
    }).toList();
  }

  void goToCollection() {
    final context = collectionKey.currentContext;

    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
        alignment: 0.02,
      );
    }
  }

  // halaman favorite
  void openFavoritePage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FavoritePage(perfumes: perfumes)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            final isWide = width >= 1000;
            final crossAxisCount = width >= 1200
                ? 4
                : width >= 800
                ? 3
                : 2;

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 40 : 22,
                      vertical: 15,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'ScentBook',
                          style: TextStyle(
                            color: goldColor,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        IconButton(
                          tooltip: 'Favorit',
                          onPressed: openFavoritePage,
                          icon: const Icon(
                            Icons.favorite_border,
                            color: goldColor,
                            size: 30,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // HERO BANNER
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 35 : 18,
                      vertical: 10,
                    ),
                    child: Container(
                      width: double.infinity,
                      constraints: BoxConstraints(
                        minHeight: isWide ? 430 : 380,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFF2DFD0), Color(0xFFD9B9A4)],
                        ),
                      ),
                      child: Stack(
                        children: [
                          //dekoratif
                          Positioned(
                            right: isWide ? 100 : 15,
                            top: 45,
                            bottom: 35,
                            child: Icon(
                              Icons.spa_outlined,
                              size: isWide ? 300 : 180,
                              color: darkColor.withOpacity(0.07),
                            ),
                          ),

                          // Isi banner
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isWide ? 75 : 30,
                              vertical: 55,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'M O R E  T H A N  A  F R A G R A N C E',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                    color: darkColor,
                                  ),
                                ),

                                const SizedBox(height: 30),

                                Text.rich(
                                  TextSpan(
                                    children: [
                                      const TextSpan(text: 'A Signature\nof '),
                                      TextSpan(
                                        text: 'Elegance',
                                        style: const TextStyle(
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ),
                                  style: TextStyle(
                                    fontSize: isWide ? 65 : 43,
                                    height: 1.08,
                                    fontWeight: FontWeight.w400,
                                    color: darkColor,
                                  ),
                                ),

                                const SizedBox(height: 25),

                                const Text(
                                  'Discover our luxurious collection\n'
                                  'crafted for unforgettable moments.',
                                  style: TextStyle(
                                    fontSize: 17,
                                    height: 1.6,
                                    color: Color(0xFF624B40),
                                  ),
                                ),

                                const SizedBox(height: 28),

                                // tombol koleksi parfume
                                ElevatedButton(
                                  onPressed: goToCollection,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: darkColor,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 28,
                                      vertical: 17,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(35),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Koleksi Parfum',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      SizedBox(width: 15),
                                      Icon(Icons.arrow_forward),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // SEARCH BAR
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: isWide ? 55 : 22),
                    child: TextField(
                      controller: searchController,
                      onChanged: (value) {
                        setState(() {
                          searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari nama atau merek parfum...',
                        hintStyle: const TextStyle(color: Color(0xFF756B62)),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: goldColor,
                          size: 27,
                        ),
                        suffixIcon: searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  searchController.clear();
                                  setState(() {
                                    searchQuery = '';
                                  });
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 22,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 35),

                  // COLLECTION TITLE
                  Padding(
                    key: collectionKey,
                    padding: EdgeInsets.symmetric(horizontal: isWide ? 55 : 22),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Koleksi Parfum',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                            color: darkColor,
                          ),
                        ),

                        Text(
                          '${filteredPerfumes.length} Produk',
                          style: const TextStyle(
                            color: goldColor,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // PRODUCT GRID
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.all(80),
                      child: Center(
                        child: CircularProgressIndicator(color: goldColor),
                      ),
                    )
                  else if (errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.all(60),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.cloud_off_outlined,
                              size: 50,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 15),
                            Text(errorMessage!),
                            const SizedBox(height: 15),
                            ElevatedButton(
                              onPressed: loadPerfumes,
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (filteredPerfumes.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(70),
                      child: Center(
                        child: Text(
                          'Parfum tidak ditemukan.',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 55 : 22,
                      ),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredPerfumes.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 25,
                          childAspectRatio: isWide ? 0.72 : 0.58,
                        ),
                        itemBuilder: (context, index) {
                          final perfume = filteredPerfumes[index];

                          return ValueListenableBuilder<Set<int>>(
                            valueListenable: FavoriteStore.favorites,
                            builder: (context, favorites, child) {
                              return PerfumeCard(
                                perfume: perfume,
                                isFavorite: favorites.contains(perfume.id),
                                onFavorite: () {
                                  FavoriteStore.toggle(perfume.id);
                                },
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          DetailPage(perfumeId: perfume.id),
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                    ),

                  // FOOTER
                  const SizedBox(height: 60),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    color: const Color(0xFFEDE4D9),
                    child: const Column(
                      children: [
                        Text(
                          'ScentBook',
                          style: TextStyle(
                            color: goldColor,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Discover your signature scent.',
                          style: TextStyle(color: Color(0xFF756B62)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}