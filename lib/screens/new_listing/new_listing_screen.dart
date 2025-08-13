import 'dart:convert';
import 'dart:math';
import 'dart:ui' as img;
import 'package:permission_handler/permission_handler.dart';
import 'package:projem/models/listing_model.dart';
import 'package:projem/services/firestore_service.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:projem/services/storage_service.dart';
import 'package:projem/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;


class NewListingScreen extends StatefulWidget {
  const NewListingScreen ({Key? key}) : super(key : key) ;

  @override
  State<NewListingScreen> createState() => _NewListingScreenState();
}

class _NewListingScreenState extends State<NewListingScreen> {
  String? _selectedCategory;
  String? _selectedCity;
  String? _selectedDistrict;
  List<String> _cities = [];
  List<String> _districts = [];
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  String? _imageUrl;
  bool _isUploading = false;
  final String imgbbApiKey = '6a2d55fe3e187e21f10a512a576b171d';
  // Boyut sınırları
  final double maxImageWidth = 500;
  final double maxImageHeight = 500;
  final double maxFileSizeMB = 10;


  @override
  void initState() {
    super.initState();
    fetchCities();
  }

  Future<void> fetchCities() async {
    final response = await http.get(Uri.parse("https://turkiyeapi.dev/api/v1/provinces"));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List cityList = data['data'];
      setState(() {
        _cities = cityList.map((city) => city['name'].toString()).toList();
      });
    } else {
      print("Şehirler alınamadı: ${response.statusCode}");
    }
  }

  Future<void> fetchDistricts(String cityName) async {
    final response = await http.get(Uri.parse("https://turkiyeapi.dev/api/v1/provinces"));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final city = data['data'].firstWhere((c) => c['name'] == cityName);
      setState(() {
        _districts = List<String>.from(city['districts'].map((d) => d['name']));
        _selectedDistrict = null;
      });
    }
  }
  Future<void> pickImageAndUpload() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: maxImageWidth,
        maxHeight: maxImageHeight,
        imageQuality: 85, // %85 kalite (0-100 arası)
      );

      if (pickedFile == null) return;

      // Dosya boyutu kontrolü (2MB sınırı)
      final file = File(pickedFile.path);
      final fileSizeMB = file.lengthSync() / (1024 * 1024);
      if (fileSizeMB > maxFileSizeMB) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Resim boyutu $maxFileSizeMB MB'tan küçük olmalı")),
        );
        return;
      }

      setState(() => _isUploading = true);

      // Resmi yeniden boyutlandırma (opsiyonel)
      final bytes = await pickedFile.readAsBytes();
      final img.Image? image = img.decodeImage(bytes);

      if (image != null) {
        final resizedImage = img.copyResize(
          image,
          width: maxImageWidth.toInt(),
          height: maxImageHeight.toInt(),
          maintainAspect: true,
        );

        final compressedBytes = img.encodeJpg(resizedImage, quality: 85);
        String base64Image = base64Encode(compressedBytes);

        final response = await http.post(
          Uri.parse('https://api.imgbb.com/1/upload?key=$imgbbApiKey'),
          body: {
            'image': base64Image,
            'name': 'listing_${DateTime.now().millisecondsSinceEpoch}',
          },
        ).timeout(const Duration(seconds: 30));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          setState(() => _imageUrl = data['data']['url']);
        } else {
          throw Exception('API hatası: ${response.statusCode}');
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hata: ${e.toString()}")),
      );
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _saveListing() async {

    if (_formKey.currentState!.validate() && _imageUrl != null ){
      final priceText = _priceController.text.trim();
      final parsedPrice = int.tryParse(priceText) ?? 0;
      final user = FirebaseAuth.instance.currentUser;
      if(user ==null) return;
      print("İlan ekleyen uid: ${user.uid}");
      try{
        await FirestoreService().addListing(
            title: _titleController.text,
            description: _descController.text,
            category: _selectedCategory!,
            price: priceText,
            userId: user.uid,
            imageUrl: _imageUrl!, // Yeni alan
            city: _selectedCity!,
            district: _selectedDistrict!,
        );

        if(!mounted) return;
        Navigator.pop(context);
      } catch (e){
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("hata : $e")),
        );
      }

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("tüm alanları doldurun ve foto seçin")),
      );
    }

  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Yeni ilan Ekle")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [

              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: ['Elektronik', 'Mobilya','Giyim'].map((category) {
                    return DropdownMenuItem(value: category,child: Text(category));
                  }).toList(),
                  onChanged: (value){
                    setState(() {
                      _selectedCategory = value;
                    });
                  },
                validator: (value) => value == null ? 'Kategori seçin' : null,
              ),

              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedCity,
                decoration: const InputDecoration(labelText: 'İl'),
                items: _cities.map((city) {
                  return DropdownMenuItem(value: city, child: Text(city));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCity = value;
                    fetchDistricts(value!);
                  });
                },
                validator: (value) => value == null ? 'İl seçin' : null,
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _selectedDistrict,
                decoration: const InputDecoration(labelText: 'İlçe'),
                items: _districts.map((district) {
                  return DropdownMenuItem(value: district, child: Text(district));
                }).toList(),
                onChanged: (value) => setState(() => _selectedDistrict = value),
                validator: (value) => value == null ? 'İlçe seçin' : null,
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Başlık"),
                validator: (value) => value!.isEmpty ? "Zorunlu" : null,
              ),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: "Açıklama"),
                maxLines: 2,
                validator: (value) => value!.isEmpty ? "Zorunlu" : null,
              ),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: "Fiyat (Tl)"),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? "Zorunlu" : null,
              ),
              const SizedBox(height: 20,),

              GestureDetector(
                onTap: _isUploading ? null : pickImageAndUpload,
                child: Container(
                  height: 180,
                  width: double.infinity, // Ekran genişliğine uyumlu
                  constraints: BoxConstraints(
                    maxWidth: 500, // Maksimum genişlik sınırı
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[100],
                  ),
                  clipBehavior: Clip.antiAlias, // Köşeleri düzgün kes
                  child: _isUploading
                      ? const Center(child: CircularProgressIndicator())
                      : _imageUrl == null
                      ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo, size: 40, color: Colors.grey[600]),
                      const SizedBox(height: 8),
                      Text(
                        "Resim Seç (Max ${maxImageWidth.toInt()}px, ${maxFileSizeMB}MB)",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  )
                      : Image.network(
                    _imageUrl!,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      return progress == null
                          ? child
                          : Container(
                        color: Colors.grey[200],
                        child: Center(
                          child: CircularProgressIndicator(
                            value: progress.expectedTotalBytes != null
                                ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error, color: Colors.red),
                            Text("Resim yüklenemedi", style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _saveListing,
                child: const Text("Kaydet"),
              )

            ],
          ),
        ),
      ),


    );
  }
}
