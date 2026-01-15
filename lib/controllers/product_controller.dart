import 'package:get/get.dart';
import '../database/database_helper.dart';
import '../models/product.dart';
import '../models/stock_history.dart';
import '../constants/app_constants.dart';
import '../services/image_service.dart';

/// GetX Controller for Product Management
class ProductController extends GetxController {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final ImageService _imageService = ImageService.instance;

  // Observable states
  final RxList<Product> products = <Product>[].obs;
  final RxList<Product> filteredProducts = <Product>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;
  final Rx<Product?> selectedProduct = Rx<Product?>(null);
  final RxList<StockHistory> stockHistory = <StockHistory>[].obs;

  // Form states
  final RxString selectedImagePath = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadProducts();
  }

  /// Load all products from database
  Future<void> loadProducts() async {
    isLoading.value = true;
    try {
      final loadedProducts = await _db.getAllProducts();
      products.assignAll(loadedProducts);
      _applyFilter();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load products: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Apply search filter
  void _applyFilter() {
    if (searchQuery.value.isEmpty) {
      filteredProducts.assignAll(products);
    } else {
      filteredProducts.assignAll(
        products.where((p) => 
          p.productId.toLowerCase().contains(searchQuery.value.toLowerCase())
        ).toList(),
      );
    }
  }

  /// Search products by ID
  void searchProducts(String query) {
    searchQuery.value = query;
    _applyFilter();
  }

  /// Validate Product ID format (5 alphanumeric characters)
  bool validateProductId(String productId) {
    if (productId.length != AppConstants.productIdLength) return false;
    return RegExp(r'^[a-zA-Z0-9]+$').hasMatch(productId);
  }

  /// Check if Product ID already exists
  Future<bool> isProductIdUnique(String productId) async {
    return !(await _db.productIdExists(productId));
  }

  /// Add new product
  Future<bool> addProduct({
    required String productId,
    required String name,
    required String description,
    required int currentStock,
    String? imagePath,
  }) async {
    try {
      // Validate product ID
      if (!validateProductId(productId)) {
        Get.snackbar('Error', 'Product ID must be exactly 5 alphanumeric characters');
        return false;
      }

      // Check uniqueness
      if (!(await isProductIdUnique(productId))) {
        Get.snackbar('Error', 'Product ID already exists');
        return false;
      }

      final now = DateTime.now();
      final product = Product(
        productId: productId.toUpperCase(),
        name: name,
        description: description,
        currentStock: currentStock,
        imagePath: imagePath,
        createdAt: now,
        updatedAt: now,
        addedBy: AppConstants.addedByUsername,
      );

      await _db.insertProduct(product);
      await loadProducts();
      Get.snackbar('Success', 'Product added successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to add product: $e');
      return false;
    }
  }

  /// Update existing product
  Future<bool> updateProduct({
    required String productId,
    required String name,
    required String description,
    required int currentStock,
    String? imagePath,
    String? oldImagePath,
  }) async {
    try {
      final existingProduct = await _db.getProductById(productId);
      if (existingProduct == null) {
        Get.snackbar('Error', 'Product not found');
        return false;
      }

      // Delete old image if changed
      if (oldImagePath != null && imagePath != oldImagePath) {
        await _imageService.deleteImage(oldImagePath);
      }

      final updatedProduct = existingProduct.copyWith(
        name: name,
        description: description,
        currentStock: currentStock,
        imagePath: imagePath,
        updatedAt: DateTime.now(),
      );

      await _db.updateProduct(updatedProduct);
      await loadProducts();
      Get.snackbar('Success', 'Product updated successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update product: $e');
      return false;
    }
  }

  /// Delete product
  Future<bool> deleteProduct(String productId) async {
    try {
      final product = await _db.getProductById(productId);
      if (product?.imagePath != null) {
        await _imageService.deleteImage(product!.imagePath!);
      }
      await _db.deleteProduct(productId);
      await loadProducts();
      Get.snackbar('Success', 'Product deleted successfully');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete product: $e');
      return false;
    }
  }

  /// Update stock and log history
  Future<bool> updateStock(String productId, int change) async {
    try {
      final product = await _db.getProductById(productId);
      if (product == null) {
        Get.snackbar('Error', 'Product not found');
        return false;
      }

      final newStock = product.currentStock + change;
      if (newStock < 0) {
        Get.snackbar('Error', 'Stock cannot be negative');
        return false;
      }

      // Log stock history
      final history = StockHistory(
        productId: productId,
        previousStock: product.currentStock,
        newStock: newStock,
        changeAmount: change,
        timestamp: DateTime.now(),
      );
      await _db.addStockHistory(history);

      // Update product
      final updatedProduct = product.copyWith(
        currentStock: newStock,
        updatedAt: DateTime.now(),
      );
      await _db.updateProduct(updatedProduct);
      await loadProducts();
      
      // Update selected product if viewing details
      if (selectedProduct.value?.productId == productId) {
        selectedProduct.value = updatedProduct;
        await loadStockHistory(productId);
      }

      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update stock: $e');
      return false;
    }
  }

  /// Load stock history for a product
  Future<void> loadStockHistory(String productId) async {
    try {
      final history = await _db.getStockHistory(productId);
      stockHistory.assignAll(history);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load stock history: $e');
    }
  }

  /// Get product by ID
  Future<Product?> getProductById(String productId) async {
    return await _db.getProductById(productId);
  }

  /// Set selected product for detail view
  Future<void> setSelectedProduct(String productId) async {
    selectedProduct.value = await _db.getProductById(productId);
    if (selectedProduct.value != null) {
      await loadStockHistory(productId);
    }
  }

  /// Pick image from gallery
  Future<String?> pickImageFromGallery() async {
    final path = await _imageService.pickFromGallery();
    if (path != null) {
      selectedImagePath.value = path;
    }
    return path;
  }

  /// Capture image from camera
  Future<String?> captureImageFromCamera() async {
    final path = await _imageService.captureFromCamera();
    if (path != null) {
      selectedImagePath.value = path;
    }
    return path;
  }

  /// Clear selected image
  void clearSelectedImage() {
    selectedImagePath.value = '';
  }
}
