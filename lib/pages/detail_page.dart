import 'package:flutter/material.dart';

import '../models/perfume_model.dart';
import '../services/perfume_api_service.dart';
import '../services/favorite_store.dart';

class DetailPage extends StatefulWidget {
  final int perfumeId;

  const DetailPage({super.key, required this.perfumeId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final PerfumeApiService api = PerfumeApiService();

  late Future<PerfumeModel> perfumeFuture;

  int selectedImageIndex = 0;

  static const Color backgroundColor = Color(0xFFF8F5F0);
  static const Color goldColor = Color(0xFFAD8954);
  static const Color textColor = Color(0xFF29251F);

  @override
  void initState() {
    super.initState();
    perfumeFuture = api.getPerfumeDetail(widget.perfumeId);
  }

  // MENGHAPUS GAMBAR PERTAMA DAN TERAKHIR
  List<String> getProductImages(PerfumeModel perfume) {
    final allImages = <String>[
      perfume.thumbnail,
      ...perfume.images,
    ].where((url) => url.trim().isNotEmpty).toSet().toList();

    if (allImages.length > 2) {
      return allImages.sublist(1, allImages.length - 1);
    }

    return allImages;
  }

  void retryLoading() {
    setState(() {
      selectedImageIndex = 0;
      perfumeFuture = api.getPerfumeDetail(widget.perfumeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Parfum',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 23,
          ),
        ),
      ),
      body: FutureBuilder<PerfumeModel>(
        future: perfumeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: goldColor),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 55,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 15),
                  const Text('Gagal memuat detail parfum'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: retryLoading,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final perfume = snapshot.data!;
          final images = getProductImages(perfume);

          if (selectedImageIndex >= images.length) {
            selectedImageIndex = 0;
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 850;

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 35 : 20,
                  vertical: 20,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1450),
                    child: isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 6,
                                child: buildGallery(
                                  images,
                                  selectedImageIndex,
                                  true,
                                ),
                              ),
                              const SizedBox(width: 35),
                              Expanded(
                                flex: 5,
                                child: buildProductInformation(perfume),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildGallery(images, selectedImageIndex, false),
                              const SizedBox(height: 30),
                              buildProductInformation(perfume),
                            ],
                          ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // GALERI FOTO PRODUK
  Widget buildGallery(List<String> images, int selectedIndex, bool isWide) {
    final mainImage = images.isNotEmpty ? images[selectedIndex] : '';

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isWide && images.length > 1) ...[
              SizedBox(
                width: 75,
                child: Column(
                  children: List.generate(
                    images.length,
                    (index) => thumbnailItem(images[index], index),
                  ),
                ),
              ),
              const SizedBox(width: 15),
            ],
            Expanded(
              child: Container(
                height: isWide ? 570 : 380,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),
                padding: const EdgeInsets.all(25),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: mainImage.isEmpty
                      ? const Icon(
                          Icons.image_not_supported_outlined,
                          size: 60,
                          color: Colors.grey,
                        )
                      : Image.network(
                          mainImage,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stack) {
                            return const Center(
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                size: 55,
                                color: Colors.grey,
                              ),
                            );
                          },
                        ),
                ),
              ),
            ),
          ],
        ),

        // THUMBNAIL UNTUK LAYAR KECIL
        if (!isWide && images.length > 1) ...[
          const SizedBox(height: 15),
          SizedBox(
            height: 85,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                return thumbnailItem(images[index], index);
              },
            ),
          ),
        ],
      ],
    );
  }

  // THUMBNAIL FOTO
  Widget thumbnailItem(String url, int index) {
    final isSelected = selectedImageIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedImageIndex = index;
        });
      },
      child: Container(
        width: 75,
        height: 75,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: isSelected ? goldColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Image.network(
            url,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) {
              return const Icon(
                Icons.broken_image_outlined,
                color: Colors.grey,
              );
            },
          ),
        ),
      ),
    );
  }

  // INFORMASI PRODUK
  Widget buildProductInformation(PerfumeModel perfume) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          perfume.brand.toUpperCase(),
          style: const TextStyle(
            color: goldColor,
            fontSize: 15,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 18),

        Text(
          perfume.title,
          style: const TextStyle(
            color: textColor,
            fontSize: 30,
            height: 1.2,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 25),

        Text(
          '\$${perfume.price.toStringAsFixed(2)}',
          style: const TextStyle(
            color: goldColor,
            fontSize: 34,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 18),

        Row(
          children: [
            const Icon(Icons.star, color: Color(0xFFFFB900), size: 25),
            const SizedBox(width: 8),
            Text(
              perfume.rating.toString(),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Rating produk',
              style: TextStyle(color: Colors.grey, fontSize: 15),
            ),
          ],
        ),

        const SizedBox(height: 38),

        const Divider(color: Color(0xFFD8CFC2), thickness: 1),

        const SizedBox(height: 28),

        const Text(
          'Deskripsi Produk',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),

        const SizedBox(height: 15),

        Text(
          perfume.description.isNotEmpty
              ? perfume.description
              : 'Deskripsi produk belum tersedia.',
          style: const TextStyle(
            fontSize: 17,
            height: 1.8,
            color: Color(0xFF514B43),
          ),
        ),

        const SizedBox(height: 25),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFF0E9DF),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Row(
            children: [
              const Icon(Icons.category_outlined, color: goldColor, size: 25),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  'Kategori: ${perfume.category}',
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        ValueListenableBuilder<Set<int>>(
          valueListenable: FavoriteStore.favorites,
          builder: (context, favorites, child) {
            final isFavorite = favorites.contains(perfume.id);

            return SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton.icon(
                onPressed: () {
                  FavoriteStore.toggle(perfume.id);
                },
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: Colors.white,
                  size: 23,
                ),
                label: Text(
                  isFavorite ? 'Hapus dari Favorit' : 'Tambah ke Favorit',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: goldColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 30),
      ],
    );
  }
}