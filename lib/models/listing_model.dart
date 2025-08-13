import 'package:cloud_firestore/cloud_firestore.dart';

class Listing {
  final String id;
  final String title;
  final String description;
  final int price;
  final String category;
  final String userId;
  final Timestamp createdAt;
  final String city;
  final String district;
  final String? imageUrl;

  Listing({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.userId,
    required this.createdAt,
    this.imageUrl,
    required this.city,
    required this.district,

  });

  factory Listing.fromMap(Map<String, dynamic> map, String id){
    return Listing(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] as num).toInt(),
      category: map['category'] ?? '',
      userId: map['userId'] ?? '',
      createdAt: map['createdAt'] ?? '',
      imageUrl: map['imageUrl'],
      city: map['city'] ?? '',
      district: map['district'] ?? '',

    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'price': title,
      'userId': userId,
      'createdAt': createdAt,
      'category': category,
      'city': city,
      'district': district,
    };
  }


  factory Listing.fromFirestore(DocumentSnapshot doc){
    final data = doc.data() as Map<String, dynamic>;
    return Listing(
      id: doc.id,
      title: data['title'],
      description: data['description'],
      price: (data['price'] as num).toInt(),
      category: data['category'],
      userId: data['userId'],
      imageUrl: data['imageUrl'],
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp)
          : Timestamp.now()
      ,
      city: data['city'] ?? '',
      district: data['district'] ?? '',
    );
  }

}

