import 'package:flutter/material.dart';
import '../models/perfume_model.dart';
import '../services/favorite_store.dart';
import '../widgets/perfume_card.dart';
import 'detail_page.dart';

class FavoritePage extends StatelessWidget {
  final List<PerfumeModel> perfumes;

  const FavoritePage({super.key, required this.perfumes});

  static const gold = Color(0xFFAD8954);
  static const dark = Color(0xFF29251F);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Parfum Favorit',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: ValueListenableBuilder<Set<int>>(
            valueListenable: FavoriteStore.favorites,
            builder: (context, favorites, child) {
              final favoritePerfumes = perfumes
                  .where((perfume) => favorites.contains(perfume.id))
                  .toList();

              if (favoritePerfumes.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.favorite_border,
                          color: gold,
                          size: 70,
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Belum Ada Favorit',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: dark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tambahkan parfum favoritmu dari halaman utama.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 22),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Kembali ke Home'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Koleksi Favorit Saya',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: dark,
                          ),
                        ),
                        Text(
                          '${favoritePerfumes.length} Produk',
                          style: const TextStyle(
                            color: gold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 280,
                            crossAxisSpacing: 18,
                            mainAxisSpacing: 18,
                            childAspectRatio: 0.72,
                          ),
                      itemCount: favoritePerfumes.length,
                      itemBuilder: (context, index) {
                        final perfume = favoritePerfumes[index];

                        return PerfumeCard(
                          perfume: perfume,
                          isFavorite: true,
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
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}