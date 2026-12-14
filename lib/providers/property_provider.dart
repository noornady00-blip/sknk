import 'package:flutter/material.dart';
import '../core/models/property_model.dart';
import '../core/models/user_model.dart';
import '../core/services/property_service.dart';

class PropertyProvider with ChangeNotifier {
  final PropertyService _propertyService = PropertyService();

  List<PropertyModel> _properties = [];
  bool _isLoading = false;
  String? _selectedUniversity;
  String? _selectedCity;
  String? _selectedHousingType;
  double _minPrice = 500;
  double _maxPrice = 10000;
  List<String> _selectedAmenities = [];
  String _searchQuery = '';

  /// Active (published) properties visible to students & guests.
  List<PropertyModel> get properties =>
      _properties.where((p) => p.status == 'active').toList();

  /// All cached properties (active + pending + rented) for admin oversight.
  List<PropertyModel> get allProperties => _propertyService.cachedProperties;

  bool get isLoading => _isLoading;
  String? get selectedUniversity => _selectedUniversity;
  String? get selectedCity => _selectedCity;
  String? get selectedHousingType => _selectedHousingType;
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;
  List<String> get selectedAmenities => _selectedAmenities;
  String get searchQuery => _searchQuery;

  String? get lastError => _propertyService.lastFirestoreError;

  List<PropertyModel> get favoriteProperties =>
      _propertyService.getFavoriteProperties();

  List<PropertyModel> getPropertiesForOwner(String ownerId) {
    if (ownerId.isEmpty) return [];
    final all = _propertyService.cachedProperties;
    return all.where((p) => p.ownerId == ownerId).toList();
  }

  Future<void> init({String? ownerId, bool isAdmin = false}) async {
    _isLoading = true;
    notifyListeners();
    await _propertyService.init(ownerId: ownerId, isAdmin: isAdmin);
    _properties = _propertyService.cachedProperties;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> refreshForUser(UserModel? user) async {
    await init(
      ownerId: user?.isOwner == true ? user!.uid : null,
      isAdmin: user?.isAdmin == true,
    );
  }

  bool isFavorite(String propertyId) => _propertyService.isFavorite(propertyId);

  Future<void> toggleFavorite(String propertyId) async {
    await _propertyService.toggleFavorite(propertyId);
    notifyListeners();
  }

  Future<void> addProperty(PropertyModel property) async {
    _isLoading = true;
    notifyListeners();
    await _propertyService.addProperty(property);
    _properties = _propertyService.cachedProperties;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateProperty(PropertyModel property) async {
    _isLoading = true;
    notifyListeners();
    await _propertyService.updateProperty(property);
    _properties = _propertyService.cachedProperties;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> submitOwnerPaymentAndAutoPublish({
    required PropertyModel property,
    required String screenshotUrl,
    required double feeAmount,
    required double ownerPercent,
  }) async {
    final updated = property.copyWith(
      status: 'active',
      ownerPaymentStatus: 'paid',
      ownerFeeAmount: feeAmount,
      ownerCommissionPercent: property.ownerCommissionPercent ?? ownerPercent,
      ownerTransferScreenshotUrl: screenshotUrl,
      ownerFeePaidAt: DateTime.now().toIso8601String(),
    );
    await updateProperty(updated);
  }

  Future<void> deleteProperty(String propertyId) async {
    _isLoading = true;
    notifyListeners();
    await _propertyService.deleteProperty(propertyId);
    _properties = _propertyService.cachedProperties;
    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void setFilter({
    String? university,
    String? city,
    String? housingType,
    double? minPrice,
    double? maxPrice,
    List<String>? amenities,
  }) {
    if (university != null) _selectedUniversity = university;
    if (city != null) _selectedCity = city;
    if (housingType != null) _selectedHousingType = housingType;
    if (minPrice != null) _minPrice = minPrice;
    if (maxPrice != null) _maxPrice = maxPrice;
    if (amenities != null) _selectedAmenities = amenities;
    _applyFilters();
  }

  void resetFilters() {
    _selectedUniversity = null;
    _selectedCity = null;
    _selectedHousingType = null;
    _minPrice = 500;
    _maxPrice = 10000;
    _selectedAmenities = [];
    _searchQuery = '';
    _properties = _propertyService.cachedProperties;
    notifyListeners();
  }

  void _applyFilters() {
    _properties = _propertyService.filterProperties(
      query: _searchQuery,
      university: _selectedUniversity,
      governorate: _selectedCity,
      housingType: _selectedHousingType,
      minPrice: _minPrice,
      maxPrice: _maxPrice,
      selectedAmenities: _selectedAmenities,
    );
    notifyListeners();
  }
}
