import 'package:flutter/material.dart';
import 'package:projem/models/listing_model.dart';
import 'package:projem/services/firestore_service.dart';

class ListingProvider with ChangeNotifier{
  final FirestoreService _firestoreService =FirestoreService();
  Stream<List<Listing>>? _listingsStream;
  Stream<List<Listing>>? get listingsStream=> _listingsStream;


  List<Listing> _listings=[];
  List<Listing> get listings => _listings;

  bool _isLoading = false;
  bool get isLoading => _isLoading;


  void fetchListings() {
    _firestoreService.getListings().listen((data) {
      _listings=data;
      notifyListeners();
    });
  }

  Future<void> fetchListingsByCategory(String category) async {
    try {
      _listingsStream = FirestoreService().getListingsByCategory(category);
      notifyListeners();
    } catch (e) {
      throw Exception("Kategoriye göre ilanlar getirilemedi: $e");
    }
  }



}