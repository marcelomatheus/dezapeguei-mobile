import 'package:flutter/foundation.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/database/hive_service.dart';
import '../../../categories/data/repositories/category_repository.dart';
import '../../../categories/domain/models/category_model.dart';
import '../../data/repositories/offer_repository.dart';
import '../../domain/models/offer_model.dart';
import 'dart:io';

enum OffersState { initial, loading, loaded, error }

class OffersProvider extends ChangeNotifier {
  final OfferRepository _offerRepository;
  final CategoryRepository _categoryRepository;

  OffersState _state = OffersState.initial;
  List<OfferModel> _offers = [];
  List<CategoryModel> _categories = [];
  String? _errorMessage;

  OfferStatus? _statusFilter = OfferStatus.ACTIVE;
  String? _categoryFilter;
  String? _searchQuery;

  OffersState get state => _state;
  List<OfferModel> get offers => _offers;
  List<CategoryModel> get categories => _categories;
  String? get errorMessage => _errorMessage;
  OfferStatus? get statusFilter => _statusFilter;
  String? get categoryFilter => _categoryFilter;
  String? get searchQuery => _searchQuery;

  List<OfferModel> get filteredOffers {
    var filtered = _offers;

    if (_statusFilter != null) {
      filtered = filtered.where((o) => o.status == _statusFilter).toList();
    }

    if (_categoryFilter != null && _categoryFilter!.isNotEmpty) {
      filtered = filtered
          .where((o) => o.categoryId == _categoryFilter)
          .toList();
    }

    if (_searchQuery != null && _searchQuery!.isNotEmpty) {
      final query = _searchQuery!.toLowerCase();
      filtered = filtered.where((o) {
        return o.title.toLowerCase().contains(query) ||
            o.description.toLowerCase().contains(query) ||
            o.keywords.any((k) => k.word.toLowerCase().contains(query));
      }).toList();
    }

    return filtered;
  }

  OffersProvider(this._offerRepository, this._categoryRepository) {
    _loadCachedData();
    fetchOffers();
    fetchCategories();
  }

  void _loadCachedData() {
    final cachedOffers = HiveService.getCachedOffers();
    if (cachedOffers != null) {
      _offers = cachedOffers.map((json) => OfferModel.fromJson(json)).toList();
    }

    final cachedCategories = HiveService.getCachedCategories();
    if (cachedCategories != null) {
      _categories = cachedCategories
          .map((json) => CategoryModel.fromJson(json))
          .toList();
    }

    if (_offers.isNotEmpty || _categories.isNotEmpty) {
      _state = OffersState.loaded;
      notifyListeners();
    }
  }

  Future<void> fetchOffers({
    OfferStatus? status,
    String? categoryId,
    String? sellerId,
    String? search,
  }) async {
    try {
      _state = OffersState.loading;
      _errorMessage = null;
      notifyListeners();

      _offers = await _offerRepository.getOffers(
        status: status,
        categoryId: categoryId,
        sellerId: sellerId,
        search: search,
      );

      await HiveService.cacheOffers(_offers.map((o) => o.toJson()).toList());

      _state = OffersState.loaded;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _state = OffersState.error;
      notifyListeners();
    }
  }

  Future<void> fetchCategories() async {
    try {
      _categories = await _categoryRepository.getCategories();
      await HiveService.cacheCategories(
        _categories.map((c) => c.toJson()).toList(),
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching categories: $e');
    }
  }

  Future<OfferModel?> getOfferById(String id) async {
    try {
      return await _offerRepository.getOfferById(id);
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    }
  }

  Future<bool> createOffer({
    required String title,
    required String description,
    required double price,
    required String categoryId,
    required String sellerId,
    required OfferCondition condition,
    List<File>? images,
    double? promotion,
    List<String>? keywords,
    List<Map<String, String>>? specifications,
  }) async {
    try {
      _state = OffersState.loading;
      notifyListeners();

      List<String>? imageUrls;
      if (images != null && images.isNotEmpty) {
        imageUrls = await _offerRepository.uploadImages(images);
      }

      final offer = await _offerRepository.createOffer(
        title: title,
        description: description,
        price: price,
        categoryId: categoryId,
        sellerId: sellerId,
        condition: condition,
        imageUrl: imageUrls,
        promotion: promotion,
        keywords: keywords,
        specifications: specifications,
      );

      _offers.insert(0, offer);
      await HiveService.cacheOffers(_offers.map((o) => o.toJson()).toList());

      _state = OffersState.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _state = OffersState.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateOffer({
    required String id,
    required String title,
    required String description,
    required double price,
    required String categoryId,
    required OfferCondition condition,
    List<String>? existingImageUrls,
    List<File>? newImages,
    double? promotion,
    List<Map<String, String>>? specifications,
    OfferStatus? status,
  }) async {
    try {
      _state = OffersState.loading;
      notifyListeners();

      List<String> finalImages = List<String>.from(existingImageUrls ?? []);
      if (newImages != null && newImages.isNotEmpty) {
        final uploaded = await _offerRepository.uploadImages(newImages);
        finalImages.addAll(uploaded);
      }

      final updated = await _offerRepository.updateOffer(
        id: id,
        title: title,
        description: description,
        price: price,
        categoryId: categoryId,
        condition: condition,
        imageUrl: finalImages,
        promotion: promotion,
        specifications: specifications,
        status: status,
      );

      final index = _offers.indexWhere((o) => o.id == id);
      if (index != -1) {
        _offers[index] = updated;
      } else {
        _offers.insert(0, updated);
      }

      await HiveService.cacheOffers(_offers.map((o) => o.toJson()).toList());

      _state = OffersState.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _state = OffersState.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateOfferStatus(String id, OfferStatus status) async {
    try {
      await _offerRepository.updateOffer(id: id, status: status);

      final index = _offers.indexWhere((o) => o.id == id);
      if (index != -1) {
        final updatedOffer = await _offerRepository.getOfferById(id);
        _offers[index] = updatedOffer;
        await HiveService.cacheOffers(_offers.map((o) => o.toJson()).toList());
        notifyListeners();
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> deleteOffer(String id) async {
    try {
      await _offerRepository.deleteOffer(id);

      _offers.removeWhere((o) => o.id == id);
      await HiveService.cacheOffers(_offers.map((o) => o.toJson()).toList());
      notifyListeners();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<List<String>> uploadImages(List<File> images) async {
    try {
      return await _offerRepository.uploadImages(images);
    } catch (e) {
      rethrow;
    }
  }

  void applyFilters({OfferStatus? status, String? categoryId, String? search}) {
    _statusFilter = status;
    _categoryFilter = categoryId;
    _searchQuery = search;
    notifyListeners();
  }

  void clearFilters() {
    _statusFilter = OfferStatus.ACTIVE;
    _categoryFilter = null;
    _searchQuery = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    if (_state == OffersState.error) {
      _state = OffersState.loaded;
    }
    notifyListeners();
  }
}
