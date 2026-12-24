# Wortloom

**[English](README.md) | [Türkçe](README.tr.md)**

Almanca, İngilizce ve İspanyolca öğrenirken kelime, gramer ve cümle notlarını düzenli tutmak için geliştirilmiş sade ve çapraz platform bir dil defteri uygulaması.

**Canlı Web Sürümü:** [wortloom.nicat.dev](https://wortloom.nicat.dev)\
**İndirmeler (Windows / Android):** [GitHub Releases](https://github.com/nikowtc/Wortloom/releases)

## Özellikler

* **Çoklu Dil & Kategori Desteği:** Almanca (`de`), İngilizce (`en`) ve İspanyolca (`es`) için kelime, gramer ve cümle kayıtları.
* **Misafir Modu & Bulut Senkronizasyonu:** Hesap açmadan yerel depolama (`SharedPreferences`) ile çevrimdışı kullanım veya Firebase ile cihazlar arası senkronizasyon.
* **Güvenli Veri İzolasyonu:** E-posta doğrulaması zorunlu Firebase Auth ve kullanıcı bazlı Cloud Firestore güvenlik kuralları (`users/{userId}/entries/{entryId}`).
* **Tarih Filtreleme & İstatistikler:** Günlük hızlı geçiş, tarih aralığı filtreleme ve basit ilerleme özeti.
* **Özel Karakter Çubuğu:** Dille uyumlu özel karakterleri (ör. `ä, ö, ü, ß, ñ`) tek tıkla ekleme.
* **Tema & Arayüz:** Warm Paper (açık) / Warm Charcoal (koyu) tema desteği ve Türkçe / İngilizce arayüz seçeneği.

## Teknoloji Yığını

* **Framework:** Flutter & Dart
* **Backend / Auth:** Firebase Authentication, Cloud Firestore
* **Yerel Depolama:** SharedPreferences (misafir modu ve tercihler)
* **Web Barındırma:** Vercel

## Kurulum ve Çalıştırma

```bash
git clone https://github.com/nikowtc/Wortloom.git
cd Wortloom
flutter pub get
flutter run
```

Web derlemesi almak için:

```bash
flutter build web --release
```

## Lisans

Bu proje kişisel/eğitim amaçlı geliştirilmektedir.