import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/shoe_model.dart';

class ShoesProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<Shoe> _allShoes = [];
  List<Shoe> _featuredShoes = [];
  List<Shoe> _searchResults = [];
  List<String> _categories = ['All', 'Running', 'Casual', 'Formal', 'Sports', 'Sneakers'];
  String _selectedCategory = 'All';
  bool _isLoading = false;
  String _searchQuery = '';

  List<Shoe> get allShoes => _allShoes;
  List<Shoe> get featuredShoes => _featuredShoes;
  List<Shoe> get searchResults => _searchResults;
  List<String> get categories => _categories;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  List<Shoe> get filteredShoes {
    if (_selectedCategory == 'All') {
      return _allShoes;
    }
    return _allShoes.where((shoe) => shoe.category == _selectedCategory).toList();
  }

  Future<void> loadShoes() async {
    _isLoading = true;
    notifyListeners();

    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('shoes')
          .orderBy('createdAt', descending: true)
          .get();

      _allShoes = snapshot.docs
          .map((doc) => Shoe.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      _featuredShoes = _allShoes.where((shoe) => shoe.isFeatured).toList();
    } catch (e) {
      print('Error loading shoes: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> searchShoes(String query) async {
    _searchQuery = query;
    
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    try {
      // Search by name, brand, and category
      _searchResults = _allShoes.where((shoe) {
        final searchTerm = query.toLowerCase();
        return shoe.name.toLowerCase().contains(searchTerm) ||
               shoe.brand.toLowerCase().contains(searchTerm) ||
               shoe.category.toLowerCase().contains(searchTerm);
      }).toList();
    } catch (e) {
      print('Error searching shoes: $e');
    }

    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<List<Shoe>> getShoesByCategory(String category) async {
    try {
      QuerySnapshot snapshot;
      if (category == 'All') {
        snapshot = await _firestore
            .collection('shoes')
            .orderBy('createdAt', descending: true)
            .get();
      } else {
        snapshot = await _firestore
            .collection('shoes')
            .where('category', isEqualTo: category)
            .orderBy('createdAt', descending: true)
            .get();
      }

      return snapshot.docs
          .map((doc) => Shoe.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Error getting shoes by category: $e');
      return [];
    }
  }

  Future<Shoe?> getShoeById(String shoeId) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection('shoes')
          .doc(shoeId)
          .get();

      if (doc.exists) {
        return Shoe.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
    } catch (e) {
      print('Error getting shoe by ID: $e');
    }
    return null;
  }

  List<Shoe> getSimilarShoes(Shoe shoe, {int limit = 4}) {
    return _allShoes
        .where((s) => s.id != shoe.id && 
                     (s.category == shoe.category || s.brand == shoe.brand))
        .take(limit)
        .toList();
  }
}
