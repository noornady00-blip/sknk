import 'package:flutter/material.dart';
import '../core/models/viewing_model.dart';
import '../core/services/viewing_service.dart';

class ViewingProvider with ChangeNotifier {
  final ViewingService _viewingService = ViewingService();

  List<ViewingModel> _viewings = [];
  bool _isLoading = false;

  List<ViewingModel> get viewings => _viewings;
  List<ViewingModel> get adminViewings => _viewings;
  bool get isLoading => _isLoading;

  ViewingProvider() {
    _viewings = _viewingService.cachedViewings;
  }

  Future<void> fetchViewings(String userId, bool isOwner) async {
    _isLoading = true;
    notifyListeners();
    _viewings = await _viewingService.fetchViewingsForUser(userId, isOwner);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> requestViewing(ViewingModel viewing) async {
    _isLoading = true;
    notifyListeners();
    await _viewingService.requestViewing(viewing);
    _viewings = _viewingService.cachedViewings;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchAllForAdmin() async {
    _isLoading = true;
    notifyListeners();
    _viewings = await _viewingService.fetchAllViewingsForAdmin();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateStatus(String viewingId, String newStatus) async {
    await _viewingService.updateViewingStatus(viewingId, newStatus);
    _viewings = _viewingService.cachedViewings;
    notifyListeners();
  }

  void clear() {
    _viewings = [];
    notifyListeners();
  }
}

