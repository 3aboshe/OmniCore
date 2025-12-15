import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../datasources/local/database.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(
    productDao: ProductDao(AppDatabase.instance),
  );
});

class ProductRepository {
  final ProductDao _productDao;

  ProductRepository({required ProductDao productDao}) : _productDao = productDao;

  Future<List<Product>> getProducts(String organizationId) async {
    return await _productDao.getProducts(organizationId);
  }

  Stream<List<Product>> watchProducts(String organizationId) {
    return _productDao.watchProducts(organizationId);
  }

  Future<void> addProduct(Product product) async {
    await _productDao.insertOrUpdateProduct(product);
  }

  Future<void> clearProducts(String organizationId) async {
    await _productDao.clearProducts(organizationId);
  }
}
