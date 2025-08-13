import 'package:flutter/material.dart';
import 'package:projem/models/listing_model.dart';
import 'package:projem/services/firestore_service.dart';
import 'package:projem/services/favorite_service.dart';
import 'listing_detail_screen.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Favoriler")),
      body: StreamBuilder<List<String>>(
        stream: FavoriteService().getFavoriteListingIds(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final favIds = snapshot.data!;
          if (favIds.isEmpty) {
            return const Center(child: Text("Henüz favori yok"));
          }
          return StreamBuilder<List<Listing>>(
            stream: FirestoreService().getListings(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final allListings = snapshot.data!;
              final favListings = allListings.where((listing) => favIds.contains(listing.id)).toList();
              return ListView.builder(
                itemCount: favListings.length,
                itemBuilder: (context, index) {
                  final listing = favListings[index];
                  return ListTile(
                    title: Text(listing.title),
                    subtitle: Text("${listing.price} TL"),
                    onTap: () {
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
          );
        },
      ),
    );
  }
  }


