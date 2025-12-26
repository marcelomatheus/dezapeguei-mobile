import 'package:flutter/foundation.dart';
import '../../../categories/data/repositories/category_repository.dart';
import '../../../categories/domain/models/category_model.dart';
import '../../../../core/database/hive_service.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryRepository _repository;

  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  CategoryProvider(this._repository) {
    _loadCachedCategories();
    fetchCategories();
  }

  void _loadCachedCategories() {
    final cached = HiveService.getCachedCategories();
    if (cached != null) {
      _categories = cached.map((json) => CategoryModel.fromJson(json)).toList();
      notifyListeners();
    }
  }

  Future<void> fetchCategories({String? search}) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _categories = await _repository.getCategories(search: search);

      await HiveService.cacheCategories(
        _categories.map((c) => c.toJson()).toList(),
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  CategoryModel? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  String getCategoryName(String id) {
    final category = getCategoryById(id);
    return category?.name ?? 'Categoria desconhecida';
  }
}
