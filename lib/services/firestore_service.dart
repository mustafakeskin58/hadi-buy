import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:projem/models/listing_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService{

  final _auth= FirebaseAuth.instance;
  final FirebaseFirestore  _db = FirebaseFirestore.instance;


  Future<void> addListing( {
    required String title,
    required String description,
    required String price,
    required String userId,
    required String category,
    required String imageUrl,
    required String city,
    required String district,
}) async {
    try{
      final int parsedPrice = int.tryParse(price) ?? 0;
    await _db.collection("listings").add({
      "title" : title,
      "description" : description,
      "price" : parsedPrice,
      "userId" : userId,
      'category': category,
      "createdAt" : FieldValue.serverTimestamp(),
      'imageUrl': imageUrl,
      'city': city,
      'district': district,
    });
  } catch(e){
      throw Exception('ilan eklenemdi: $e');
    }
}
  Future<void> addListingModel(Listing listing) async{
    await _db.collection("listings").add({
      'title' : listing.title,
      'description' : listing.description,
      'price' : listing.price,
      'userId' : listing.userId,
      'createdAt' : FieldValue.serverTimestamp(),
    });
  }


Stream<List<Listing>> getListings() {
  return _db
      .collection("listings")
      .orderBy("createdAt",descending:true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) =>Listing.fromMap(doc.data(),doc.id)).toList());
}

Future<void> toggleFavorite(String listingId) async {
    final userId = _auth.currentUser!.uid;
    final favRef = _db.collection("users").doc(userId).collection("favorites").doc(listingId);

    final doc = await favRef.get();
    if(doc.exists){
     await favRef.delete(); // varsa çıkar
    } else
      {
        await favRef.set({"addedAt" : Timestamp.now()});
      }
}

  Future<bool> isFavorite(String listingId) async {
    final userId = _auth.currentUser!.uid;
    final favDoc = await _db
        .collection("users")
        .doc(userId)
        .collection("favorites")
        .doc(listingId)
        .get();
    return favDoc.exists;
   }

  Future<List<String>> getAllFavoritesIds() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final snapshot =await _db
    .collection('users')
    .doc(userId)
    .collection('favorites')
    .get();
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  Future<void> addFavorite(String listingId) async{
    final userId = FirebaseAuth.instance.currentUser!.uid;
    await _db
    .collection('users')
    .doc(userId)
    .collection('favorites')
    .doc(listingId)
    .set({});
  }

  Future<void> removeFavorite(String listingId) async{
    final userId = FirebaseAuth.instance.currentUser!.uid;
    await _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(listingId)
        .delete();
  }

  Stream<List<Listing>> getListingsByCategory(String category) {
    return _db
        .collection("listings")
        .where("category", isEqualTo: category)
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Listing.fromMap(doc.data(), doc.id)).toList());
  }

  Stream<List<Listing>> getListingsByUserId(String userId) {
    return _db
        .collection("listings")
        .where("userId", isEqualTo: userId)
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Listing.fromMap(doc.data(), doc.id)).toList());
  }



}





