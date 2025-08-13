import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:projem/models/listing_model.dart';
import 'package:projem/services/firestore_service.dart';
import 'package:provider/provider.dart';
import 'package:projem/providers/favorite_provider.dart';
import 'package:projem/services/favorite_service.dart';

import 'ChatScreen.dart';


class ListingDetailScreen extends StatefulWidget {
  final Listing listing;
  const ListingDetailScreen({super.key,required this.listing});



  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  bool isFav = false;
  bool isLoading=false;

  @override
  void initState(){
    super.initState();
    _checkFavorite();
  }

  Future<void> _checkFavorite() async {
  final fav = await FirestoreService().isFavorite(widget.listing.id);
  setState(() {
    isFav=fav;
    isLoading=false;
  });
  }

  Future<void> _toggleFavorite() async {
    await FirestoreService().toggleFavorite(widget.listing.id);
    _checkFavorite(); // güncelle
  }

  Future<String> _fetchSellerName() async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(widget.listing.userId).get();
    return doc.exists ? doc['name'] : 'Bilinmiyor';
  }



  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.listing.title),
        actions: [
          StreamBuilder<bool>(
              stream: FavoriteService().isFavorite(widget.listing.id),
              builder: (context,snapshot){
                final isFav=snapshot.data ?? false;
                return IconButton(
                    icon: Icon(
                      isFav? Icons.favorite : Icons.favorite_sharp,
                      color: isFav? Colors.red : Colors.deepPurpleAccent,
                    ),
                    onPressed: (){
                      if(isFav) {
                        FavoriteService().removeFromFavorites(widget.listing.id);
                      } else{
                        FavoriteService().addToFavorites(widget.listing.id);
                      }
                    },

                );
              }
          )



        ],
      ),




          body: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
          children: [
              if (widget.listing.imageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                    child: Image.network(widget.listing.imageUrl!),
    ),
                const SizedBox(height: 12),
                Text("Fiyat: ${widget.listing.price} TL",style: const TextStyle(fontSize: 20)),

                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      "${widget.listing.city ?? 'Şehir belirtilmemiş'} - ${widget.listing.district ?? 'İlçe belirtilmemiş'}",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),






                const SizedBox(height: 12),
                FutureBuilder<String>(
                  future: _fetchSellerName(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Text("Satıcı: Yükleniyor...");
                    }
                    if (snapshot.hasError) {
                      return const Text("Satıcı: Bilgi alınamadı");
                    }
                    return Text("Satıcı: ${snapshot.data}", style: const TextStyle(fontWeight: FontWeight.bold));
                  },
                ),


                const SizedBox(height: 12),
                Text("Açıklama :", style: const TextStyle(fontWeight: FontWeight.bold,)),
                Text(widget.listing.description),
                const SizedBox(height: 20),

                Text("Eklenme Tarihi : ${widget.listing.createdAt.toDate().toLocal()}"),

                ElevatedButton(
                  onPressed: () {
                    final currentUser = FirebaseAuth.instance.currentUser;
                    if (currentUser == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Mesajlaşmak için giriş yapın")),
                      );
                      return;
                    }
                    final chatId = "${currentUser.uid}_${widget.listing.userId}_${widget.listing.id}";
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          chatId: chatId,
                          listing: widget.listing,
                          sellerId: widget.listing.userId,
                        ),
                      ),
                    );
                  },
                  child: const Text("Satıcıyla Mesajlaş"),
                ),
              ],





            ),


      ),
          ),
    );
  }
}


