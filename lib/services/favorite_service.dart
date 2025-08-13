import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoriteService{
  final _db = FirebaseFirestore.instance;
  String get _userId => FirebaseAuth.instance.currentUser!.uid;

  // favori ekle
  Future<void> addToFavorites(String listingId) async {
  await _db
      .collection("users")
      .doc(_userId)
      .collection("favorites")
      .doc(listingId)
      .set({});
}


  Future<void> removeFromFavorites(String listingId) async {
    await _db
        .collection("users")
        .doc(_userId)
        .collection("favorites")
        .doc(listingId)
        .delete();
  }

   Stream<bool> isFavorite(String listingId)  {
    return _db
        .collection("users")
        .doc(_userId)
        .collection("favorites")
        .doc(listingId)
        .snapshots()
        .map((doc)=> doc.exists);
  }

  Stream<List<String>> getFavoriteListingIds(){
    return _db
        .collection("users")
        .doc(_userId)
        .collection("favorites")
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toList());
  }






}