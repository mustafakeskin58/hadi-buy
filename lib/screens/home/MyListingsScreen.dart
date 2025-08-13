import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/listing_model.dart';
import '../../services/firestore_service.dart';
import 'listing_detail_screen.dart';

class MyListingsScreen extends StatelessWidget {
  const MyListingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text("Giriş yapmanız gerekli")),
      );
    }

    final listingsRef = FirebaseFirestore.instance
        .collection("listings")
        .where("userId", isEqualTo: currentUser.uid)
        .orderBy("createdAt", descending: true);

    print("Aktif kullanıcı uid: ${currentUser.uid}");

    return Scaffold(
      appBar: AppBar(title: const Text("İlanlarım")),
      body: StreamBuilder<QuerySnapshot>(
        stream: listingsRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Hata: ${snapshot.error}"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Hiç ilan eklememişsiniz"));
          }

          final listings = snapshot.data!.docs;

          return ListView.builder(
            itemCount: listings.length,
            itemBuilder: (context, index) {
              final data = listings[index];




              return ListTile(
                title: Text(data["title"] ?? "Başlıksız"),
                subtitle: Text("${data["price"]} TL"),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    data.reference.delete();
                  },
                ),
                onTap: () {
                  final listing = Listing(
                    id: data.id,
                    title: data["title"],
                    description: data["description"],
                    price: data["price"],
                    category: data["category"],
                    imageUrl: data["imageUrl"],
                    userId: data["userId"],
                    city: data["city"],
                    district: data["district"],
                    createdAt: data["createdAt"],
                  );

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ListingDetailScreen(listing: listing),
                    ),
                  );
                },
              );
            },

          );

        },
      ),
    );
  }
}

