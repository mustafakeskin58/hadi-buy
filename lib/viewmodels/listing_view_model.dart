import 'package:flutter/material.dart';
import 'package:projem/models/listing_model.dart';
import 'package:projem/services/firestore_service.dart';

class ListingViewModel extends ChangeNotifier{
  final FirestoreService _firestoreService=FirestoreService();

  Stream<List<Listing>>? _listingsStream;
  Stream<List<Listing>>? get listingsStream => _listingsStream ;



  Future<void> addListing(Listing listing) async{
    await _firestoreService.addListingModel(listing);
    notifyListeners();
  }

   void fetchListingsByCategory(String category)  {
    print("kategoriye göre filtreleme :$category");
    _listingsStream=_firestoreService.getListingsByCategory(category);
    notifyListeners();
  }
  void clearFilter(){
    _listingsStream = null;
    notifyListeners();
  }

  void clearListingsStream(){
    print("filtre temizlendi, tüm ilanlar getirilecek");
    _listingsStream = null;
    notifyListeners();
  }

}