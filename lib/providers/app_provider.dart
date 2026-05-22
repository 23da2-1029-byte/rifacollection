import 'package:flutter/foundation.dart';

class AppProvider extends ChangeNotifier {
  String _selectedCategory = 'All';
  int _currentNavIndex = 0;
  String _searchQuery = '';

  String get selectedCategory => _selectedCategory;
  int get currentNavIndex => _currentNavIndex;
  String get searchQuery => _searchQuery;

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setNavIndex(int index) {
    _currentNavIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }
}
