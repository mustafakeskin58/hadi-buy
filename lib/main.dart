import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:projem/screens/auth/login_screen.dart';
import 'package:projem/screens/home/home_screen.dart';
import 'package:projem/screens/new_listing/new_listing_screen.dart';
import 'package:projem/screens/home/listing_detail_screen.dart';
import 'package:projem/viewmodels/listing_view_model.dart';
import 'package:provider/provider.dart';
import 'package:projem/providers/listing_provider.dart';
import 'package:projem/providers/favorite_provider.dart';
import 'package:projem/viewmodels/favorite_view_model.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(
    MultiProvider(
        providers: [
          //ChangeNotifierProvider(create: (_) =>  FavoriteProvider()),
          //ChangeNotifierProvider(create: (_) => ListingViewModel()),
          //ChangeNotifierProvider(create: (_) => ListingProvider()..fetchListings()),
          ChangeNotifierProvider(create: (_) => FavoriteProvider()..loadFavorites()),
        ],
      child: const MyApp(),
    ),

  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return  MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/' : (context) => LoginPage(),
        '/home' : (context) => const HomeScreen(),
        '/new-listing' : (context) => const NewListingScreen(),
      },
    );
  }
}
