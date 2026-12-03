
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/app_colors.dart';
import '../../services/api_service.dart';

class EditProductScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const EditProductScreen({
    super.key,
    required this.product,
  });

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();

  List<dynamic> categories = [];

  int? selectedCategory;
  File? selectedImage;

  bool isLoading = false;
  bool isLoadingCategories = true;

  String get existingImage =>
      widget.product['image']?.toString() ?? '';

  @override
  void initState() {
    super.initState();

    nameController.text =
        widget.product['name']?.toString() ?? '';

    descriptionController.text =
        widget.product['description']?.toString() ?? '';

    priceController.text =
        widget.product['price']?.toString() ?? '';

    stockController.text =
        widget.product['stock']?.toString() ?? '';

    selectedCategory = int.tryParse(
      widget.product['category_id']?.toString() ?? '',
    );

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

      List<dynamic> data = [];

      if (response is List) {
        data = response;
      } else if (response is Map && response['data'] is List) {
        data = response['data'];
      } else if (response is Map &&
          response['categories'] is List) {
        data = response['categories'];
      }

      if (!mounted) return;

      setState(() {
        categories = data;

        if (selectedCategory != null &&
            !categories.any(
              (category) =>
                  int.tryParse(category['id'].toString()) ==
                  selectedCategory,
            )) {
          selectedCategory = null;
        }

        isLoadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoadingCategories = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat kategori: $e')),
      );
    }
  }

  Future<void> chooseImage() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null && mounted) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<void> updateProduct() async {
    if (nameController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        stockController.text.trim().isEmpty ||
        selectedCategory == null) {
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
          content: Text('Harga harus lebih dari 0.'),
        ),
      );
      return;
    }

    if (stock == null || stock < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Stok tidak boleh kurang dari 0.'),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final id = widget.product['id'];

      final fields = {
        'name': nameController.text.trim(),
        'description': descriptionController.text.trim(),
        'price': price.toString(),
        'stock': stock.toString(),
        'category_id': selectedCategory.toString(),
      };

      if (selectedImage != null) {
        final imageBytes = await selectedImage!.readAsBytes();

        final fileName = selectedImage!.path
            .split(Platform.pathSeparator)
            .last;

        await ApiService.uploadImage(
          '/products/$id',
          imageBytes,
          fileName,
          method: 'PUT',
          fields: fields,
        );
      } else {
        await ApiService.put('/products/$id', fields);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk berhasil diperbarui.'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui produk: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  InputDecoration decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(
        icon,
        color: AppColors.primary,
      ),
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.all(15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget textField(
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
        decoration: decoration(label, icon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Edit Produk',
          style: TextStyle(
            color: AppColors.darkPurple,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.darkPurple,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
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
                border: Border.all(
                  color: AppColors.border,
                ),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Perbarui Produk',
                          style: TextStyle(
                            color: AppColors.darkPurple,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Ubah informasi produk FloraCraft.',
                          style: TextStyle(
                            color: AppColors.darkPurple,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.edit_note_rounded,
                    color: AppColors.primary,
                    size: 40,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            GestureDetector(
              onTap: isLoading ? null : chooseImage,
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.lavender,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.border,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(19),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (selectedImage != null)
                        Image.file(
                          selectedImage!,
                          fit: BoxFit.cover,
                        )
                      else if (existingImage.isNotEmpty)
                        Image.network(
                          existingImage,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                size: 45,
                                color: AppColors.primary,
                              ),
                            );
                          },
                        )
                      else
                        const Center(
                          child: Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 45,
                            color: AppColors.primary,
                          ),
                        ),

                      Positioned(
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
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi Produk',
                    style: TextStyle(
                      color: AppColors.darkPurple,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 18),

                  textField(
                    nameController,
                    'Nama Produk',
                    Icons.local_florist_outlined,
                  ),

                  textField(
                    descriptionController,
                    'Deskripsi Produk',
                    Icons.description_outlined,
                    maxLines: 3,
                  ),

                  textField(
                    priceController,
                    'Harga',
                    Icons.payments_outlined,
                    keyboardType:
                        const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),

                  textField(
                    stockController,
                    'Stok',
                    Icons.inventory_2_outlined,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 3),

                  DropdownButtonFormField<int>(
                    initialValue: selectedCategory,
                    decoration: decoration(
                      'Kategori Produk',
                      Icons.category_outlined,
                    ),
                    items: categories.map((category) {
                      return DropdownMenuItem<int>(
                        value: int.tryParse(
                          category['id'].toString(),
                        ),
                        child: Text(
                          category['name']?.toString() ?? '',
                        ),
                      );
                    }).toList(),
                    onChanged: isLoading ||
                            isLoadingCategories
                        ? null
                        : (value) {
                            setState(() {
                              selectedCategory = value;
                            });
                          },
                  ),

                  if (isLoadingCategories)
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: LinearProgressIndicator(),
                    ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : updateProduct,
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
                          : const Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.save_outlined,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Simpan Perubahan',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
