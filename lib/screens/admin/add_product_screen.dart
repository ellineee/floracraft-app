
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/app_colors.dart';
import '../../services/api_service.dart';

class AddProductScreen extends StatefulWidget {
  final Map<String, dynamic>? product;

  const AddProductScreen({
    super.key,
    this.product,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();

  List<dynamic> categories = [];

  int? selectedCategory;
  Uint8List? selectedImageBytes;
  String? selectedImageName;

  bool isLoading = false;

  bool get isEditing => widget.product != null;

  String get existingImage =>
      widget.product?['image']?.toString() ?? '';

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      final product = widget.product!;

      nameController.text = product['name']?.toString() ?? '';
      descriptionController.text =
          product['description']?.toString() ?? '';
      priceController.text = product['price']?.toString() ?? '';
      stockController.text = product['stock']?.toString() ?? '';

      selectedCategory =
          int.tryParse(product['category_id']?.toString() ?? '');
    }

    loadCategories();
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    stockController.dispose();
    super.dispose();
  }

  Future<void> loadCategories() async {
    try {
      final response = await ApiService.get('/categories');

      if (!mounted) return;

      setState(() {
        if (response is List) {
          categories = response;
        } else if (response is Map &&
            response['categories'] is List) {
          categories = response['categories'];
        } else if (response is Map &&
            response['data'] is List) {
          categories = response['data'];
        } else {
          categories = [];
        }

        if (selectedCategory != null &&
            !categories.any(
              (category) =>
                  int.tryParse(category['id'].toString()) ==
                  selectedCategory,
            )) {
          selectedCategory = null;
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat kategori: $e')),
      );
    }
  }

  Future<void> chooseImage() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        selectedImageBytes = bytes;
        selectedImageName = image.name;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih gambar: $e')),
      );
    }
  }

  Future<void> saveProduct() async {
    if (nameController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        stockController.text.trim().isEmpty ||
        selectedCategory == null ||
        (!isEditing && selectedImageBytes == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi semua data produk.'),
        ),
      );
      return;
    }

    final price = double.tryParse(priceController.text.trim());
    final stock = int.tryParse(stockController.text.trim());

    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harga harus berupa angka lebih dari 0.'),
        ),
      );
      return;
    }

    if (stock == null || stock < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Stok harus berupa angka 0 atau lebih.'),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final fields = {
        'name': nameController.text.trim(),
        'description': descriptionController.text.trim(),
        'price': priceController.text.trim(),
        'stock': stockController.text.trim(),
        'category_id': selectedCategory.toString(),
      };

      final endpoint = isEditing
          ? '/products/${widget.product!['id']}'
          : '/products';

      if (selectedImageBytes != null) {
        await ApiService.uploadImage(
          endpoint,
          selectedImageBytes!,
          selectedImageName ?? 'product.jpg',
          method: isEditing ? 'PUT' : 'POST',
          fields: fields,
        );
      } else if (isEditing) {
        await ApiService.put(endpoint, fields);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Produk berhasil diperbarui.'
                : 'Produk berhasil ditambahkan.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan produk: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.primary),
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.all(15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        enabled: !isLoading,
        decoration: _decoration(label, icon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Produk' : 'Tambah Produk',
          style: const TextStyle(
            color: AppColors.darkPurple,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.darkPurple,
        elevation: 0,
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
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildImagePicker(),
              const SizedBox(height: 22),
              _buildForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.lavender,
            Color(0xFFF2EAFB),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Perbarui Produk' : 'Produk Baru',
                  style: const TextStyle(
                    color: AppColors.darkPurple,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isEditing
                      ? 'Ubah informasi produk FloraCraft.'
                      : 'Tambahkan bunga handmade ke koleksi FloraCraft.',
                  style: const TextStyle(
                    color: AppColors.darkPurple,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.local_florist_rounded,
            color: AppColors.primary,
            size: 40,
          ),
        ],
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: isLoading ? null : chooseImage,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.lavender,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(19),
          child: selectedImageBytes != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(
                      selectedImageBytes!,
                      fit: BoxFit.cover,
                    ),
                    _imageEditIcon(),
                  ],
                )
              : existingImage.isNotEmpty
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          existingImage,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _imagePlaceholder(),
                        ),
                        _imageEditIcon(),
                      ],
                    )
                  : _imagePlaceholder(),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate_outlined,
          size: 45,
          color: AppColors.primary,
        ),
        SizedBox(height: 9),
        Text(
          'Pilih Foto Produk',
          style: TextStyle(
            color: AppColors.darkPurple,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Tekan untuk memilih gambar dari galeri',
          style: TextStyle(
            color: AppColors.grey,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _imageEditIcon() {
    return Positioned(
      right: 10,
      top: 10,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.edit_outlined,
          color: AppColors.primary,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.lilac.withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEditing ? 'Edit Informasi Produk' : 'Informasi Produk',
            style: const TextStyle(
              color: AppColors.darkPurple,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          _textField(
            nameController,
            'Nama Produk',
            Icons.local_florist_outlined,
          ),
          _textField(
            descriptionController,
            'Deskripsi Produk',
            Icons.description_outlined,
            maxLines: 3,
          ),
          _textField(
            priceController,
            'Harga',
            Icons.payments_outlined,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),
          _textField(
            stockController,
            'Stok',
            Icons.inventory_2_outlined,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 3),
          DropdownButtonFormField<int>(
            value: selectedCategory,
            decoration: _decoration(
              'Kategori Produk',
              Icons.category_outlined,
            ),
            items: categories.map((category) {
              return DropdownMenuItem<int>(
                value: int.tryParse(category['id'].toString()),
                child: Text(category['name']?.toString() ?? ''),
              );
            }).toList(),
            onChanged: isLoading
                ? null
                : (value) {
                    setState(() => selectedCategory = value);
                  },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: isLoading ? null : saveProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: AppColors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.save_outlined, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          isEditing
                              ? 'Simpan Perubahan'
                              : 'Simpan Produk',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}