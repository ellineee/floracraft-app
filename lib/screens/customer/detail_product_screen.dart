
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../config/app_colors.dart';
import '../../models/product_model.dart';
import '../../services/api_service.dart';
import '../../services/cart_service.dart';
import 'cart_screen.dart';

class DetailProductScreen extends StatefulWidget {
  final ProductModel product;

  const DetailProductScreen({
    super.key,
    required this.product,
  });

  @override
  State<DetailProductScreen> createState() =>
      _DetailProductScreenState();
}

class _DetailProductScreenState extends State<DetailProductScreen> {
  bool isAdding = false;
  bool isLoadingRole = true;
  String? userRole;

  @override
  void initState() {
    super.initState();
    loadUserRole();
  }

  // Mengambil role pengguna yang sedang login
  Future<void> loadUserRole() async {
    try {
      final role = await ApiService.getRole();

      if (!mounted) return;

      setState(() {
        userRole = role;
        isLoadingRole = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        userRole = null;
        isLoadingRole = false;
      });
    }
  }

  String formatPrice(double price) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(price);
  }

  Future<void> addToCart() async {
    if (isAdding || userRole != 'pelanggan') return;

    setState(() {
      isAdding = true;
    });

    try {
      final currentCart = await CartService.getCart();

      final index = currentCart.indexWhere(
        (item) => item['id'] == widget.product.id,
      );

      if (index != -1) {
        final currentQuantity =
            currentCart[index]['quantity'] as int;

        if (currentQuantity >= widget.product.stock) {
          throw Exception(
            'Jumlah produk sudah mencapai batas stok.',
          );
        }
      }

      await CartService.addProduct(
        id: widget.product.id,
        name: widget.product.name,
        price: widget.product.price,
        stock: widget.product.stock,
        image: widget.product.image,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Produk berhasil ditambahkan ke keranjang.',
          ),
          backgroundColor: AppColors.success,
          action: SnackBarAction(
            label: 'Lihat',
            textColor: AppColors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CartScreen(),
                ),
              );
            },
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isAdding = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background.withOpacity(0.85),
        foregroundColor: AppColors.darkPurple,
        elevation: 0,
        title: const Text(
          'Detail Produk',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bag.png'),
            fit: BoxFit.cover,
            opacity: 0.20,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProductImage(),
              const SizedBox(height: 22),
              _buildProductInformation(),
              const SizedBox(height: 22),
              _buildDescription(),
              const SizedBox(height: 15),
              _buildStockInformation(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomButton(),
    );
  }

  Widget _buildProductImage() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.lilac.withOpacity(0.20),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: AspectRatio(
          aspectRatio: 1,
          child: widget.product.image != null &&
                  widget.product.image!.isNotEmpty
              ? Image.network(
                  widget.product.image!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return _imagePlaceholder();
                  },
                )
              : _imagePlaceholder(),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: AppColors.lavender,
      child: const Center(
        child: Icon(
          Icons.local_florist,
          color: AppColors.primary,
          size: 90,
        ),
      ),
    );
  }

  Widget _buildProductInformation() {
    final product = widget.product;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (product.categoryName != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.lavender,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                product.categoryName!,
                style: const TextStyle(
                  color: AppColors.darkPurple,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            product.name,
            style: const TextStyle(
              color: AppColors.darkPurple,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            formatPrice(product.price),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Deskripsi Produk',
          style: TextStyle(
            color: AppColors.darkPurple,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            widget.product.description.isNotEmpty
                ? widget.product.description
                : 'Belum ada deskripsi produk.',
            style: const TextStyle(
              color: AppColors.grey,
              fontSize: 13,
              height: 1.7,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStockInformation() {
    final stock = widget.product.stock;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.lavender,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Stok Produk',
              style: TextStyle(
                color: AppColors.darkPurple,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '$stock tersedia',
            style: TextStyle(
              color: stock > 0
                  ? AppColors.success
                  : AppColors.error,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    // Tombol hanya ditampilkan untuk pelanggan
    if (isLoadingRole || userRole != 'pelanggan') {
      return const SizedBox.shrink();
    }

    final isAvailable = widget.product.stock > 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.lilac.withOpacity(0.12),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton.icon(
          onPressed: isAvailable && !isAdding
              ? addToCart
              : null,
          icon: isAdding
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.white,
                  ),
                )
              : const Icon(Icons.shopping_bag_outlined),
          label: Text(
            isAdding
                ? 'Menambahkan...'
                : isAvailable
                    ? 'Tambah ke Keranjang'
                    : 'Stok Habis',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            disabledBackgroundColor: AppColors.border,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
      ),
    );
  }
}
