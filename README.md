# 🛒 Hadi-Buy

Hadi-Buy, Flutter ile geliştirilmiş, kullanıcıların ilan ekleyip görüntüleyebildiği modern bir mobil uygulamadır.  
Uygulama Firebase altyapısını kullanarak güvenli giriş, ilan ekleme, arama, favorilere ekleme gibi özellikler sunar.  
İlan eklerken şehir ve ilçe seçme, fotoğraf yükleyip linke çevirerek Firestore’a kaydetme özellikleri bulunur.  
Fotoğraf yükleme sürecinde özel bir API kullanılarak dosya link formatına dönüştürülür.  
Şu anda geliştirme aşamasındadır, ancak temel özellikler tamamlanmıştır.

---

## 🚀 Özellikler
- [x] Kullanıcı kayıt & giriş sistemi (Firebase Authentication)
- [x] İlan ekleme (şehir ve ilçe seçimi ile)
- [x] Fotoğraf yükleme ve API üzerinden linke çevirme
- [x] İlan listeleme (Cloud Firestore)
- [x] Favori sistemi
- [x] Kategoriye göre filtreleme
- [x] İlan arama özelliği
- [ ] Responsive tasarım

---

## 🛠 Kullanılan Teknolojiler
- **Flutter**
- **Firebase Authentication**
- **Cloud Firestore**
- **Providers**
- **Özel API**: Fotoğraf yükleme → URL’ye çevirme
- **Flutter setState** (state management)
- **Responsive UI Design** (devam ediyor)

---

## 📸 Ekran Görüntüleri
| Ana Sayfa | Detay Sayfası | Favoriler || İlan listesi | Drawer Menu | Mesajlar | Login | İlan Ekle | Register |
|-----------|--------------|-----------|
| ![Ana Sayfa](assets/images/homepage.png) | ![Detay](assets/images/detay.png) | ![Favoriler](assets/images/favoripage.png) |
| ![İlan Listesi](assets/images/ilanlarım.png) | ![Drawer Menu](assets/images/drawermenu.png) | ![Mesajlar](assets/images/mesajlist.png) | ![Mesajlar](assets/images/mesajsohbet.png)
| ![Login](assets/images/login.png) | ![İlan Ekle](assets/images/ilanekle.png) | ![Register](assets/images/register.png) |

---

## 📦 Kurulum
```bash
git clone https://github.com/mustafakeskin58/hadi-buy.git
cd hadi-buy
flutter pub get
flutter run