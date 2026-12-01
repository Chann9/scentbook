import 'package:flutter/material.dart';
import '../models/perfume_model.dart';

class PerfumeCard extends StatelessWidget {
  final PerfumeModel perfume;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onTap;

  const PerfumeCard({
    super.key,
    required this.perfume,
    required this.isFavorite,
    required this.onFavorite,
    required this.onTap,
  });

  static const List<Color> collectionColors = [
    Color(0xFF55445F),
    Color(0xFFB58B3D),
    Color(0xFFAD725D),
    Color(0xFF243C59),
    Color(0xFF687D70),
  ];

  Widget buildProductImage(List<String> urls, int index) {
    if (index >= urls.length) {
      return const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 42,
          color: Colors.grey,
        ),
      );
    }

    return Image.network(
      urls[index],
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stack) {
        // Jika gambar pertama gagal, coba gambar berikutnya.
        return buildProductImage(urls, index + 1);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final panelColor =
        collectionColors[(perfume.id - 1) % collectionColors.length];

    // Gunakan thumbnail terlebih dahulu, lalu gambar cadangan dari API.
    final imageUrls = <String>[
      perfume.thumbnail,
      ...perfume.images,
    ].where((url) => url.trim().isNotEmpty).toSet().toList();

    return ClipPath(
      clipper: OrganicCardClipper(),
      child: Material(
        color: const Color(0xFFF8F5F0),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Column(
                children: [
                  // AREA GAMBAR
                  Expanded(
                    flex: 7,
                    child: Container(
                      width: double.infinity,
                      color: const Color(0xFFF8F5F0),
                      padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
                      child: buildProductImage(imageUrls, 0),
                    ),
                  ),

                  // AREA INFORMASI BERGELOMBANG
                  Expanded(
                    flex: 5,
                    child: ClipPath(
                      clipper: WavePanelClipper(),
                      child: Container(
                        width: double.infinity,
                        color: panelColor,
                        padding: const EdgeInsets.fromLTRB(20, 42, 20, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              perfume.brand.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 11,
                                letterSpacing: 1.6,
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            const SizedBox(height: 9),

                            Text(
                              perfume.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                height: 1.25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const Spacer(),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    '\$${perfume.price.toStringAsFixed(2)}',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: Color(0xFFFFD16B),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      perfume.rating.toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            const Text(
                              'DISCOVER SCENT  →',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                letterSpacing: 1.4,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // TOMBOL FAVORIT
              Positioned(
                top: 18,
                right: 18,
                child: Material(
                  color: Colors.white,
                  elevation: 3,
                  shape: const CircleBorder(),
                  child: IconButton(
                    onPressed: onFavorite,
                    tooltip: isFavorite
                        ? 'Hapus dari favorit'
                        : 'Tambah ke favorit',
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite
                          ? Colors.redAccent
                          : const Color(0xFFAD8954),
                      size: 22,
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

// BENTUK KESELURUHAN KARTU
class OrganicCardClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(0, 48);

    path.cubicTo(0, 16, 24, 0, 55, 0);

    path.lineTo(size.width - 70, 0);

    path.cubicTo(size.width - 15, 0, size.width, 24, size.width, 65);

    path.lineTo(size.width, size.height - 55);

    path.cubicTo(
      size.width,
      size.height - 18,
      size.width - 22,
      size.height,
      size.width - 60,
      size.height,
    );

    path.lineTo(55, size.height);

    path.cubicTo(20, size.height, 0, size.height - 20, 0, size.height - 55);

    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false;
  }
}

// GELOMBANG PADA PANEL INFORMASI
class WavePanelClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(0, 30);

    path.cubicTo(
      size.width * 0.22,
      -5,
      size.width * 0.32,
      5,
      size.width * 0.52,
      22,
    );

    path.cubicTo(size.width * 0.72, 40, size.width * 0.84, 35, size.width, 5);

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false;
  }
}