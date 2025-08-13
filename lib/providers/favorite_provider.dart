import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:projem/services/firestore_service.dart';

class FavoriteProvider with ChangeNotifier{

  final  _firestoreService= FirestoreService();
  final Set<String> _favoriteIds ={};
  Set<String> get favoriteIds =>_favoriteIds;

bool isFavorite(String listingId){
  return _favoriteIds.contains(listingId);
}

  Future<void> toggleFavorite(String listingId) async {
  if (_favoriteIds.contains(listingId)){
      _favoriteIds.remove(listingId);
      await FirestoreService().removeFavorite(listingId);
    } else {
      _favoriteIds.add(listingId);
      await FirestoreService().addFavorite(listingId);
    }
    notifyListeners();
  }

  Future<void> loadFavorites() async {
    final favorites= await FirestoreService().getAllFavoritesIds();
    _favoriteIds.addAll(favorites);
    notifyListeners();
  }
}

