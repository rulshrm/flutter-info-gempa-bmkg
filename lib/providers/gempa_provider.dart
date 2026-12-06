import 'package:flutter/material.dart';
import '../models/gempa_model.dart';
import '../services/bmkg_service.dart';

class GempaProvider with ChangeNotifier {
  final BmkgService _service = BmkgService();

  GempaModel? _autoGempa;
  List<GempaModel> _gempaTerkini = [];
  List<GempaModel> _gempaDirasakan = [];

  bool _isLoading = false;
  String? _errorMessage;
  int _selectedTabIndex = 0; // 0: M >= 5.0, 1: Dirasakan
  String _searchQuery = '';
  DateTime? _lastUpdated;

  GempaModel? get autoGempa => _autoGempa;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get selectedTabIndex => _selectedTabIndex;
  String get searchQuery => _searchQuery;
  DateTime? get lastUpdated => _lastUpdated;

  List<GempaModel> get activeGempaList {
    final source = _selectedTabIndex == 0 ? _gempaTerkini : _gempaDirasakan;
    if (_searchQuery.isEmpty) return source;
    return source
        .where(
          (g) => g.wilayah.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();
  }

  Future<void> fetchAllData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.fetchAutoGempa(),
        _service.fetchGempaTerkini(),
        _service.fetchGempaDirasakan(),
      ]);

      _autoGempa = results[0] as GempaModel;
      _gempaTerkini = results[1] as List<GempaModel>;
      _gempaDirasakan = results[2] as List<GempaModel>;
      _lastUpdated = DateTime.now();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setTabIndex(int index) {
    _selectedTabIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }
}