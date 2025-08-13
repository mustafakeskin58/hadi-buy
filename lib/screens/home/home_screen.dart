import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projem/models/listing_model.dart';
import 'package:projem/screens/auth/login_screen.dart';
import 'package:projem/screens/home/listing_detail_screen.dart';
import 'package:projem/services/firestore_service.dart';
import 'package:projem/screens/home/favorite_screen.dart';

import 'MyListingsScreen.dart';
import 'message_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  String selectedCategory = "Tümü";
  Stream<List<Listing>>? listingsStream;

  TextEditingController _searchController= TextEditingController();
  String searchQuery= '' ;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    listingsStream = FirestoreService().getListings();
  }





  void _onCategoryChanged(String? value) {
    if (value == null) return;
    setState(() {
      selectedCategory = value;
      if(value=='Tümü'){
        listingsStream =FirestoreService().getListings();
      }else{
        listingsStream = FirestoreService().getListingsByCategory(value);
      }
    });
  }
  @override
  bool get wantKeepAlive=> true;


  Future<int> _getUnreadMessageCount(String currentUserId, List<QueryDocumentSnapshot> chats) async {
    int totalUnread = 0;

    for (var chat in chats) {
      final unreadMessages = await FirebaseFirestore.instance
          .collection('chats')
          .doc(chat.id)
          .collection('messages')
          .where('isRead', isEqualTo: false)
          .where('senderId', isNotEqualTo: currentUserId)
          .get();

      totalUnread += unreadMessages.size;
    }

    return totalUnread;
  }




  @override
  Widget build(BuildContext context) {

    print("StreamBuilder rebuild oldu!");
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("               HADİ-BUY",
        style: GoogleFonts.michroma(
          fontSize: 18,
          color: Colors.white,
        ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            color: Colors.white,
            onPressed: () => Navigator.pushNamed(context, '/new-listing'),
          ),
        ],
      ),

      drawer: _buildCustomDrawer(),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.3, 0.9], // Renk geçiş noktaları
            colors: [
              Color(0xFF8085EE), // Material Blue 50
              Color(0xFF565CCD), // Material Blue 100
            ],
          ),
        ),
        child: Column(
          children: [
            SizedBox(height: kToolbarHeight + 40), // AppBar yüksekliği kadar boşluk
            _buildCategoryFilter(),
            _buildSearchField(),
            Expanded(
              child: _buildListingsGrid(),
            ),
          ],
        ),
      ),



    );
  }

  Widget _buildCustomDrawer() {
    final currentUser = FirebaseAuth.instance.currentUser;
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.blue,
              image: DecorationImage(
                image: AssetImage('assets/images/background.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Text(
              "Menü",
              style: TextStyle(
                  color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),

          ),
          ListTile(
            title: const Text("Favoriler"),
            leading: const Icon(Icons.favorite, color: Colors.red),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoriteScreen()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.list,color: Colors.green,),
            title: const Text("İlanlarım"),
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => MyListingsScreen()));
            },
          ),
          // 📌 Mesajlarım
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('chats').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return _buildMesajTile(0);

              final chats = snapshot.data!.docs.where((doc) {
                final participants = doc['participants'] as List;
                return participants.contains(currentUser?.uid);
              }).toList();

              if (chats.isEmpty) {
                return _buildMesajTile(0);
              }

              return FutureBuilder<int>(
                future: _getUnreadMessageCount(currentUser!.uid, chats),
                builder: (context, unreadSnapshot) {
                  final unreadCount = unreadSnapshot.data ?? 0;
                  return _buildMesajTile(unreadCount);
                },
              );
            },
          ),
          const Divider(),
          ListTile(
            title: const Text("Ayarlar"),
            leading: const Icon(Icons.settings,color: Colors.blue,),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.exit_to_app_outlined,color: Colors.red,),
            title: const Text("Çıkış yap"),
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => LoginPage()));
            },
          ),
        ],
      ),

    );
  }

  Widget _buildMesajTile(int unreadCount) {
    return ListTile(
      title: const Text("Mesajlarım"),
      leading: const Icon(Icons.chat,color: Colors.amber,),
      trailing: unreadCount > 0
          ? CircleAvatar(
        radius: 12,
        backgroundColor: Colors.red,
        child: Text(
          unreadCount.toString(),
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      )
          : null,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MessageListScreen()),
        );
      },
    );
  }



  Widget _buildCategoryFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DropdownButton<String>(
            value: selectedCategory,
            hint: const Text("Kategori seçin"),
            isExpanded: true,
            underline: const SizedBox(),
            icon: const Icon(Icons.arrow_drop_down),
            items: ['Tümü', 'Elektronik', 'Mobilya', 'Giyim'].map((category) {
              return DropdownMenuItem(
                value: category,
                child: Text(category),
              );
            }).toList(),
            onChanged: _onCategoryChanged,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(

        decoration: BoxDecoration(
          color: Colors.white, // Arka plan rengi
          borderRadius: BorderRadius.circular(12), // Köşe yuvarlaklığı
          boxShadow: [
            BoxShadow( // Hafif gölge efekti (opsiyonel)
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: "İlan başlığına göre ara",
            prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
            border: InputBorder.none, // Varsayılan border'ı kaldırıyoruz
            contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
            filled: false, // Container rengi kullanacağımız için false
          ),
          onChanged: (value) {
            setState(() {
              searchQuery = value.toLowerCase();
            });
          },
        ),
      ),
    );
  }

  Widget _buildListingsGrid() {
    return StreamBuilder<List<Listing>>(
      stream: listingsStream,
      builder: (context, snapshot) {
        print("StreamBuilder rebuild oldu!");
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState();
        }
        final allListings=snapshot.data!;
        final filteredListings= searchQuery.isEmpty
        ? allListings
            : allListings
        .where((listing) =>
        listing.title.toLowerCase().contains(searchQuery)).toList();

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.75,
          ),

        itemCount: filteredListings.length,
        itemBuilder: (context, index) => _buildListingCard(filteredListings[index]),
        );
      },
    );
  }

  Widget _buildListingCard(Listing listing) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ListingDetailScreen(listing: listing),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Resim Alanı (Firebase Storage eklenecek)
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12)),
                ),
                child : listing.imageUrl !=null
          ? ClipRect(

                    child: Image.network(
                      listing.imageUrl!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                ),
                )
                : const Center(
                  child: Icon(Icons.image, size: 40, color: Colors.grey),
                ),
              ),
            ),

            // İlan Bilgileri
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${listing.price} TL",
                    style: TextStyle(
                      color: Colors.green[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    listing.category,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            "İlan bulunamadı",
            style: TextStyle(fontSize: 18),
          ),
          if (selectedCategory != "Tümü")
            TextButton(
              onPressed: () => _onCategoryChanged("Tümü"),
              child: const Text("Filtreyi kaldır"),
            ),
        ],
      ),
    );
  }
}