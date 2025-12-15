import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local/database.dart';
import '../../data/repositories/product_repository.dart';
import '../providers/auth_provider.dart';

final productsProvider = FutureProvider<List<Product>>((ref) async {
  final authState = ref.watch(authProvider);
  final user = authState.value;

  if (user == null) {
    return [];
  }

  final repository = ref.read(productRepositoryProvider);
  return repository.getProducts(user.organizationId);
});
