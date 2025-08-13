import 'package:flutter/material.dart';
import 'package:projem/models/listing_model.dart';

class FavoriteViewModel extends ChangeNotifier{
  final List<Listing> _favorites=[];

  List<Listing> get favorites => _favorites;

  void toggleFavorite(Listing listing) {
    if (isFavorite(listing)) {
      _favorites.removeWhere((item) => item.id == listing.id);

    } else {
      _favorites.add(listing);
    }
    notifyListeners();
  }
  bool isFavorite(Listing listing) {
    return _favorites.any((item) => item.id == listing.id);
  }
}