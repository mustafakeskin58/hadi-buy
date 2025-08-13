import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:projem/screens/auth/register_screen.dart';
import '../home/home_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginPage extends StatelessWidget {

  TextEditingController mailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool _rememberMe = false;

  void loginUser(BuildContext context) async {
    String mail = mailController.text.trim();
    String password = passwordController.text.trim();

    try {
      // Authentication giriş
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: mail,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) {
        print("Giriş başarısız.");
        return;
      }

      // Firestore'dan kullanıcı bilgisi çek
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        print("Firestore'da kullanıcı bilgisi bulunamadı.");
        return;
      }

      // Bilgileri kullanabilirsin:
      String name = userDoc.get("name");
      print("Hoş geldin $name");

      // Başarılı giriş → ana ekrana yönlendir
      Navigator.push(context, MaterialPageRoute(builder: (_) => const HomeScreen()));

    } on FirebaseAuthException catch (e) {
      print("Hata: ${e.message}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
          title: const Text(
            "Giriş Yap",style: TextStyle(color: Colors.black),

          ),


      ),
        body: Stack(
          children: [
            // Arka plan (düz siyah)
            SizedBox.expand(
              child: Image.asset(
                'assets/images/back2.png',
                fit: BoxFit.cover,
              ),
            ),

            // Resim (örneğin üstte ortalanmış)
            Positioned(
              top: -150,
              left: 0,

              child: Image.asset(
                'assets/images/clock.png',
                width: 400,
                height: 400,
              ),
            ),

            Positioned(
                top: 100,
                left: 100,
                child: Text(
                  "HADİ-BUY",
                  style: GoogleFonts.michroma( // Font adını değiştirin (örneğin: GoogleFonts.pacifico)
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
            ),



            // Giriş alanı
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 50),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  margin: const EdgeInsets.all(24.0),
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Text(
                        "Hoşgeldiniz",
                        style: GoogleFonts.josefinSans(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        controller: mailController,
                        label: 'Email',
                        hint: 'Email',
                        prefixIcon: Icons.email,
                        isPassword: false,
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        controller: passwordController,
                        label: 'Password',
                        hint: '******',
                        prefixIcon: Icons.lock,
                        isPassword: true,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Checkbox(
                                value: _rememberMe,
                                onChanged: (value) {
                                  _rememberMe = value!;
                                },
                                fillColor: MaterialStateProperty.resolveWith<Color>(
                                      (Set<MaterialState> states) {
                                    return Colors.deepPurpleAccent;
                                  },
                                ),
                              ),
                              const Text('Beni Hatırla'),
                            ],
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text(
                              'Şifremi Unuttum',
                              style: TextStyle(color: Colors.deepPurpleAccent),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () => loginUser(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Giriş yap',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => RegisterPage()),
                            );
                          },
                          child: const Text(
                            "Kayıt Ol",
                            style: TextStyle(
                              color: Colors.deepPurpleAccent,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData prefixIcon,
    required bool isPassword,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: isPassword,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(prefixIcon),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 12,
              horizontal: 16,
            ),
          ),
        ),
      ],
    );
  }
}

