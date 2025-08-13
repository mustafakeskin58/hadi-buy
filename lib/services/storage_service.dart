import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';


class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadListingImage(File imageFile) async {
    try{
      final filename=DateTime.now().millisecondsSinceEpoch.toString();
      final ref = _storage.ref().child('listing_images/$filename.jpg');
      print("yüklenecek dosya : listing_images/$filename.jpg");
      await ref.putFile(imageFile);
      return await ref.getDownloadURL();

    } catch (e) {
      print("resim yüklenirken hata :$e");
      rethrow;
    }
  }

}
