import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server/gmail.dart';
import 'package:projem/screens/auth/login_screen.dart';
import 'dart:math';
import 'dart:async';

import 'package:projem/services/mail_service.dart';

class RegisterPage extends StatelessWidget {
  TextEditingController nameController = TextEditingController();
  TextEditingController surnameController = TextEditingController();
  TextEditingController mailController = TextEditingController();




  void registerUser(BuildContext context) async {
    print("Register butonuna basıldı");

    String name = nameController.text.trim();
    String surname = surnameController.text.trim();
    String mail = mailController.text.trim();

    if (name.isEmpty || surname.isEmpty || mail.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lütfen tüm alanları doldurun"))
      );
      return;
    }

    String password = (100000 + (Random().nextInt(900000))).toString();

    try {
      // Firebase Authentication’a kayıt
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: mail,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) {
        throw Exception("Kullanıcı kaydedilemedi.");
      }

      // Firestore’a kullanıcı bilgilerini kaydet
      await FirebaseFirestore.instance.collection("users").doc(user.uid).set({
        'name': name,
        'surname': surname,
        'fullName': "$name $surname",
        'mail': mail,
        'password': password,
      });

      // Şifreyi mail ile gönder
      await sendPasswordMail(mail, password);
      print("Mail fonksiyonuna girildi");

      // Başarılı kayıt sonrası giriş ekranına yönlendir
      Navigator.push(context, MaterialPageRoute(builder: (_) => LoginPage()));
    } catch (e) {
      print("Kayıt sırasında hata: $e");
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Kayıt sırasında hata oluştu: $e"))
      );
    }
  }

  Future<void> sendPasswordMail(String userMail, String password) async {
    final smtpServer = gmail('mstf.kskn58@gmail.com', 'tujaaxqsazayfwei');

    final message = Message()
      ..from = Address('seninmail@gmail.com', 'Uygulama Adı')
      ..recipients.add(userMail)
      ..subject = 'Kayıt Şifreniz'
      ..text = 'Telefon numaranızla giriş yaparken kullanacağınız şifreniz: $password';

    try {
      final sendReport = await send(message, smtpServer);
      print('Mail gönderildi: $sendReport');

    } on MailerException catch (e) {
      print('Mail gönderilemedi MailerException: $e');
      for (var p in e.problems) {
        print('Problem kodu: ${p.code}, mesaj: ${p.msg}');
      }
    } catch (e) {
      print('Bilinmeyen hata: $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Kayıt Ol")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: nameController, decoration: InputDecoration(labelText: "Ad")),
            TextField(controller: surnameController, decoration: InputDecoration(labelText: "Soyad")),
            TextField(controller: mailController, decoration: InputDecoration(labelText: "Mail")),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => registerUser(context),
              child: Text("Kayıt Ol"),
            ),
          ],
        ),
      ),
    );
  }
}