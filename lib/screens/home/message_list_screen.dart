import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'ChatScreen.dart';

class MessageListScreen extends StatelessWidget {
  const MessageListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Mesajlarım")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('chats').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Mesaj geçmişi yok."));
          }
          final chats = snapshot.data!.docs.where((doc) {
            final participants = doc['participants'] as List;
            return participants.contains(currentUser!.uid);
          }).toList();

          if (chats.isEmpty) {
            return const Center(child: Text("Mesaj geçmişi yok."));
          }

          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chatDoc = chats[index];
              final chatId = chatDoc.id;
              final parts = chatId.split('_');

              final otherUserId = parts.firstWhere(
                    (id) => id != currentUser!.uid && id.length > 10,
                orElse: () => "Bilinmiyor",
              );
              final listingId = parts.last;

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance.collection('users').doc(otherUserId).get(),
                builder: (context, userSnapshot) {
                  final otherName = userSnapshot.hasData && userSnapshot.data!.exists
                      ? userSnapshot.data!['name']
                      : "Kullanıcı";

                  return FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance.collection('listings').doc(listingId).get(),
                    builder: (context, listingSnapshot) {
                      if (listingSnapshot.connectionState == ConnectionState.waiting) {
                        return const ListTile(
                          title: Text("Yükleniyor..."),
                        );
                      }

                      final listingTitle = listingSnapshot.hasData && listingSnapshot.data!.exists
                          ? listingSnapshot.data!['title']
                          : "İlan silinmiş";

                      return ListTile(
                        title: Text(listingTitle),
                        subtitle: Text("Karşı: $otherName"),
                        trailing: StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('chats')
                              .doc(chatId)
                              .collection('messages')
                              //.where('isRead', isEqualTo: false)
                              //.where('senderId', isNotEqualTo: currentUser!.uid)
                              .snapshots(),
                          builder: (context, unreadSnapshot) {
                            if (!unreadSnapshot.hasData) {
                              return const SizedBox.shrink();
                            }

                            final unreadCount = unreadSnapshot.data!.docs.where((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              return data['isRead'] == false &&
                                  data['senderId'] != currentUser!.uid;
                            }).length;

                            if (unreadCount == 0) {
                              return const SizedBox.shrink();
                            }

                            return CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.red,
                              child: Text(
                                unreadCount.toString(),
                                style: const TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            );
                          },
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ChatScreen(chatId: chatId)),
                          );
                        },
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
