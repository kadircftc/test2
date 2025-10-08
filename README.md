# 🏛️ Bandırma Onyedi Eylül Üniversitesi Güvenlik Yönetim Paneli

**BANÜ Güvenlik Shift Uygulaması** - Üniversite güvenlik personeli için kapsamlı yönetim sistemi

## 📋 İçindekiler

- [Proje Hakkında](#proje-hakkında)
- [Özellikler](#özellikler)
- [Teknolojiler](#teknolojiler)
- [Kurulum](#kurulum)
- [Kullanım](#kullanım)
- [Proje Yapısı](#proje-yapısı)
- [API Endpoint'leri](#api-endpointleri)
- [Güvenlik](#güvenlik)
- [Katkıda Bulunma](#katkıda-bulunma)

## 🎯 Proje Hakkında

Bu proje, Bandırma Onyedi Eylül Üniversitesi'nin güvenlik personeli için geliştirilmiş modern bir web tabanlı yönetim sistemidir. Güvenlik görevlilerinin vardiya takibi, kontrol noktası yönetimi, log kayıtları ve genel sistem yönetimi işlemlerini gerçekleştirmesini sağlar.

### 🚀 Son Güncellemeler

- **JWT Token Yönetimi**: Dio tabanlı otomatik token yenileme sistemi
- **Güvenlik İyileştirmeleri**: Refresh token mekanizması
- **Responsive Tasarım**: Tüm cihazlarda uyumlu arayüz
- **Performans Optimizasyonu**: Gelişmiş API yönetimi

## ✨ Özellikler

### 🔐 Kimlik Doğrulama ve Güvenlik
- **JWT Token Yönetimi**: Otomatik token yenileme
- **Refresh Token**: Güvenli oturum yönetimi
- **Rol Tabanlı Erişim**: Admin ve Güvenlik Personeli rolleri
- **Otomatik Logout**: Token süresi dolduğunda güvenli çıkış

### 📊 Dashboard ve Raporlama
- **Gerçek Zamanlı İstatistikler**: 
  - Tamamlanan görev sayısı
  - Aktif kullanıcı sayısı
  - Günlük check-in sayısı
- **Gelişmiş Filtreleme**: Tarih, eylem, kullanıcı bazlı filtreleme
- **Log Yönetimi**: Detaylı sistem logları ve kullanıcı aktiviteleri
- **Excel Export**: Log verilerini Excel formatında dışa aktarma

### 🏢 Organizasyon Yönetimi
- **Yerleşke Yönetimi**: Kampüs bilgileri ve düzenleme
- **Fakülte Yönetimi**: Fakülte ekleme, düzenleme, silme
- **Bina Yönetimi**: Bina bilgileri ve kat organizasyonu
- **Kat Yönetimi**: Kat seviyesi ve bina ilişkilendirme
- **Kontrol Noktası Yönetimi**: QR/NFC kod yönetimi ve koordinat bilgileri

### 👥 Kullanıcı Yönetimi
- **Kullanıcı CRUD İşlemleri**: Ekleme, düzenleme, silme
- **Rol Yönetimi**: Admin ve Güvenlik Personeli rolleri
- **Güvenlik Personeli Filtreleme**: Özel güvenlik personeli listesi
- **Kullanıcı Profil Yönetimi**: Detaylı kullanıcı bilgileri

### 🎨 Kullanıcı Deneyimi
- **Responsive Tasarım**: Mobil, tablet ve masaüstü uyumlu
- **Modern UI/UX**: Material Design 3 bileşenleri
- **Türkçe Lokalizasyon**: Tam Türkçe dil desteği
- **Tema Yönetimi**: Özelleştirilebilir renk şeması
- **Loading States**: Kullanıcı dostu yükleme göstergeleri

## 🛠️ Teknolojiler

### Frontend
- **Flutter 3.2.3+**: Cross-platform UI framework
- **Dart**: Programlama dili
- **Material Design 3**: Modern UI bileşenleri

### HTTP ve API Yönetimi
- **Dio 5.4.0**: Gelişmiş HTTP client
- **Custom Interceptors**: Otomatik token yenileme
- **Error Handling**: Kapsamlı hata yönetimi

### State Management ve Storage
- **SharedPreferences**: Yerel veri saklama
- **Singleton Pattern**: Tek instance servis yönetimi
- **Token Storage**: Güvenli token saklama

### UI/UX Kütüphaneleri
- **Google Fonts**: Özel font desteği
- **Data Table 2**: Gelişmiş tablo bileşeni
- **Calendar Date Picker 2**: Tarih seçici
- **Intl**: Uluslararasılaştırma

### Geliştirme Araçları
- **Flutter Lints**: Kod kalitesi kontrolü
- **Flutter Test**: Unit ve widget testleri

## 📦 Kurulum

### Gereksinimler
- Flutter SDK 3.2.3 veya üzeri
- Dart SDK 3.0.0 veya üzeri
- Android Studio / VS Code
- Chrome (Web geliştirme için)

### Adımlar

1. **Projeyi klonlayın:**
```bash
git clone https://github.com/your-repo/admin_web_panel.git
cd admin_web_panel
```

2. **Bağımlılıkları yükleyin:**
```bash
flutter pub get
```

3. **Backend URL'ini ayarlayın:**
```dart
// lib/services/base_url.dart
class BaseUrl {
  static const String baseUrl = 'http://your-backend-url';
}
```

4. **Uygulamayı çalıştırın:**
```bash
# Web için
flutter run -d chrome

# Android için
flutter run -d android

# iOS için
flutter run -d ios
```

## 🚀 Kullanım

### Giriş Yapma
1. Uygulama başlatıldığında login ekranı açılır
2. E-posta ve şifre bilgilerinizi girin
3. "Giriş Yap" butonuna tıklayın
4. Başarılı giriş sonrası ana panel açılır

### Dashboard
- **İstatistikler**: Üst kısımda gerçek zamanlı istatistikler
- **Filtreler**: Tarih aralığı, eylem türü ve arama filtreleri
- **Log Tablosu**: Sistem aktivitelerinin detaylı listesi
- **Export**: Excel formatında veri dışa aktarma

### Kontrol Paneli
- **Kullanıcılar**: Kullanıcı listesi ve yönetimi
- **Yerleşkeler**: Kampüs bilgileri
- **Fakülteler**: Fakülte yönetimi
- **Binalar**: Bina bilgileri ve kat organizasyonu
- **Katlar**: Kat seviyesi yönetimi
- **Kontrol Noktaları**: QR/NFC kod yönetimi

## 📁 Proje Yapısı

```
lib/
├── constants/
│   ├── app_constants.dart      # Uygulama sabitleri
│   └── scaling.dart           # Responsive tasarım utilities
├── models/
│   ├── building.dart          # Bina veri modeli
│   ├── campus.dart           # Yerleşke veri modeli
│   ├── control_point.dart    # Kontrol noktası modeli
│   ├── control_point_models.dart # Kontrol noktası alt modelleri
│   ├── faculty.dart          # Fakülte veri modeli
│   ├── floor.dart            # Kat veri modeli
│   ├── log.dart              # Log veri modeli
│   └── user.dart             # Kullanıcı veri modeli
├── screens/
│   ├── dashboard_screen.dart  # Ana dashboard ekranı
│   ├── login_screen.dart     # Giriş ekranı
│   ├── main_layout.dart      # Ana layout wrapper
│   └── control_screen.dart   # Kontrol paneli ekranı
├── services/
│   ├── api_service.dart      # Genel API servisi
│   ├── auth_service.dart     # Kimlik doğrulama servisi
│   ├── base_url.dart         # API base URL
│   ├── building_service.dart # Bina API servisi
│   ├── campus_service.dart   # Yerleşke API servisi
│   ├── control_point_service.dart # Kontrol noktası API servisi
│   ├── faculty_service.dart  # Fakülte API servisi
│   ├── floor_service.dart    # Kat API servisi
│   ├── log_service.dart      # Log API servisi
│   └── user_service.dart     # Kullanıcı API servisi
├── theme/
│   └── app_theme.dart        # Uygulama teması
├── utils/
│   └── helpers.dart          # Yardımcı fonksiyonlar
├── widgets/
│   └── custom_card.dart      # Özel card widget'ı
└── main.dart                 # Uygulama giriş noktası
```

## 🔌 API Endpoint'leri

### Kimlik Doğrulama
```http
POST /api/auth/login          # Kullanıcı girişi
POST /api/auth/refresh        # Token yenileme
POST /api/auth/logout         # Çıkış yapma
```

### Kullanıcı Yönetimi
```http
GET    /api/admin/users                    # Kullanıcı listesi
GET    /api/admin/users/security-personnel # Güvenlik personeli listesi
POST   /api/admin/users                    # Yeni kullanıcı ekleme
PUT    /api/admin/users/{id}              # Kullanıcı güncelleme
DELETE /api/admin/users/{id}              # Kullanıcı silme
```

### Organizasyon Yönetimi
```http
GET    /api/campuses                      # Yerleşke listesi
GET    /api/admin/campuses               # Admin yerleşke listesi
POST   /api/admin/campuses               # Yerleşke ekleme
PUT    /api/admin/campuses/{id}          # Yerleşke güncelleme
DELETE /api/admin/campuses/{id}          # Yerleşke silme

GET    /api/admin/faculties              # Fakülte listesi
GET    /api/admin/faculties/by-campus/{campusId} # Yerleşkeye göre fakülteler
POST   /api/admin/faculties             # Fakülte ekleme
PUT    /api/admin/faculties/{id}         # Fakülte güncelleme
DELETE /api/admin/faculties/{id}         # Fakülte silme

GET    /api/admin/buildings              # Bina listesi
GET    /api/admin/buildings/by-faculty/{facultyId} # Fakülteye göre binalar
POST   /api/admin/buildings             # Bina ekleme
PUT    /api/admin/buildings/{id}         # Bina güncelleme
DELETE /api/admin/buildings/{id}         # Bina silme

GET    /api/admin/floors                 # Kat listesi
GET    /api/admin/floors/by-building/{buildingId} # Binaya göre katlar
POST   /api/admin/floors                # Kat ekleme
PUT    /api/admin/floors/{id}            # Kat güncelleme
DELETE /api/admin/floors/{id}            # Kat silme
```

### Kontrol Noktası Yönetimi
```http
GET    /api/admin/control-points/by-floor/{floorId} # Kata göre kontrol noktaları
PUT    /api/admin/control-points/{id}               # Kontrol noktası güncelleme
```

### Log Yönetimi
```http
GET    /api/admin/logs                   # Log listesi (filtreleme destekli)
GET    /api/admin/logs/export           # Log export (Excel)
```

### Query Parametreleri (Logs)
- `StartDateUtc`: Başlangıç tarihi (ISO 8601)
- `EndDateUtc`: Bitiş tarihi (ISO 8601)
- `Action`: Eylem türü filtresi
- `UserId`: Kullanıcı ID filtresi
- `Username`: Kullanıcı adı filtresi
- `Keyword`: Anahtar kelime arama
- `Page`: Sayfa numarası
- `PageSize`: Sayfa boyutu

## 🔒 Güvenlik

### JWT Token Yönetimi
- **Access Token**: 15 dakika geçerlilik süresi
- **Refresh Token**: 7 gün geçerlilik süresi
- **Otomatik Yenileme**: 401 hatası alındığında otomatik token yenileme
- **Güvenli Saklama**: SharedPreferences ile yerel saklama

### Dio Interceptor Güvenliği
```dart
// Otomatik token ekleme
onRequest: (options, handler) async {
  final token = await getToken();
  if (token != null) {
    options.headers['Authorization'] = 'Bearer $token';
  }
  handler.next(options);
}

// 401 hatası durumunda otomatik refresh
onError: (error, handler) async {
  if (error.response?.statusCode == 401 && !_isRefreshing) {
    // Token yenileme mantığı
    final newToken = await _refreshToken();
    if (newToken != null) {
      // İsteği yeni token ile tekrar dene
      final response = await _dio.fetch(options);
      handler.resolve(response);
    } else {
      // Refresh başarısızsa logout
      await logout();
    }
  }
}
```

### Rol Tabanlı Erişim
- **Admin**: Tüm işlemlere erişim
- **SecurityPersonnel**: Sınırlı erişim
- **Otomatik Yönlendirme**: Yetkisiz erişim durumunda login sayfasına yönlendirme

## 🎨 Tema ve Tasarım

### Renk Paleti
- **Primary**: `#4F46E5` (Indigo)
- **Secondary**: `#10B981` (Emerald)
- **Tertiary**: `#F59E0B` (Amber)
- **Background**: `#F5F7FA` (Light Gray)
- **Surface**: `#FFFFFF` (White)

### Responsive Tasarım
- **Phone**: < 600px (Scale: 1.0)
- **Tablet**: 600px - 1200px (Scale: 1.2)
- **Desktop**: > 1200px (Scale: 1.5)

### Typography
- **Font Family**: Google Fonts (Roboto)
- **Scaling**: Cihaz türüne göre otomatik ölçeklendirme

## 🧪 Test

### Unit Tests
```bash
flutter test
```

### Widget Tests
```bash
flutter test test/widget_test.dart
```

### Integration Tests
```bash
flutter drive --target=test_driver/app.dart
```

## 📱 Platform Desteği

- ✅ **Web**: Chrome, Firefox, Safari, Edge
- ✅ **Android**: Android 5.0+ (API 21+)
- ✅ **iOS**: iOS 12.0+
- ✅ **Windows**: Windows 10+
- ✅ **macOS**: macOS 10.14+
- ✅ **Linux**: Ubuntu 18.04+

## 🔧 Geliştirme Araçları

### Docker Support
```dockerfile
FROM ghcr.io/cirruslabs/flutter:3.24.0 AS build
WORKDIR /app
COPY . .
RUN flutter build web --release
```

### Önerilen VS Code Extensions
- Flutter
- Dart
- Flutter Widget Snippets
- Bracket Pair Colorizer
- GitLens

## 📈 Performans

### Optimizasyonlar
- **Lazy Loading**: Sayfalama ile veri yükleme
- **Caching**: Kullanıcı bilgileri ve referans veriler için cache
- **Efficient Rebuilds**: State management optimizasyonu
- **Image Optimization**: Asset boyut optimizasyonu

### Benchmarks
- **Initial Load**: < 3 saniye
- **Navigation**: < 500ms
- **API Calls**: < 1 saniye (ortalama)
- **Memory Usage**: < 100MB (ortalama)

## 🐛 Bilinen Sorunlar

1. **Excel Export**: Büyük veri setlerinde performans sorunu
2. **Offline Mode**: Çevrimdışı mod desteği yok
3. **Push Notifications**: Gerçek zamanlı bildirim desteği yok

## 🔄 Changelog

### v1.0.0 (2024-01-15)
- ✨ **Yeni**: JWT token yönetimi ile güvenlik sistemi
- ✨ **Yeni**: Dio tabanlı HTTP client
- ✨ **Yeni**: Otomatik token yenileme mekanizması
- ✨ **Yeni**: Responsive tasarım sistemi
- ✨ **Yeni**: Kapsamlı log yönetimi
- ✨ **Yeni**: Excel export özelliği
- 🔧 **İyileştirme**: API error handling
- 🔧 **İyileştirme**: UI/UX geliştirmeleri
- 🐛 **Düzeltme**: Entity Framework tracking sorunları
- 🐛 **Düzeltme**: Circular reference hataları

## 🤝 Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Değişikliklerinizi commit edin (`git commit -m 'Add amazing feature'`)
4. Branch'inizi push edin (`git push origin feature/amazing-feature`)
5. Pull Request açın

### Geliştirme Kuralları
- Kod kalitesi için `flutter analyze` kullanın
- Commit mesajlarında [Conventional Commits](https://www.conventionalcommits.org/) formatını kullanın
- Yeni özellikler için test yazın
- Dokümantasyonu güncel tutun

## 📞 İletişim

- **Proje Maintainer**: [Your Name](mailto:your.email@example.com)
- **Üniversite**: Bandırma Onyedi Eylül Üniversitesi
- **Departman**: Bilgi İşlem Daire Başkanlığı

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır. Detaylar için [LICENSE](LICENSE) dosyasına bakın.

## 🙏 Teşekkürler

- Flutter Team - Harika framework için
- Dio Team - Güçlü HTTP client için
- Google Fonts - Ücretsiz font desteği için
- Material Design Team - Modern UI bileşenleri için

---

**🎓 Bandırma Onyedi Eylül Üniversitesi Güvenlik Yönetim Sistemi**

*Güvenlik, teknoloji ve eğitimin buluştuğu nokta.*
