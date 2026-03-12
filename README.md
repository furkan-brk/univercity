<p align="center">
  <img src="https://img.shields.io/badge/UniApp-v1.0-black?style=for-the-badge&logo=flutter&logoColor=white" alt="UniApp Badge"/>
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Go-1.21+-00ADD8?style=for-the-badge&logo=go&logoColor=white" alt="Go"/>
  <img src="https://img.shields.io/badge/PostgreSQL-15-4169E1?style=for-the-badge&logo=postgresql&logoColor=white" alt="PostgreSQL"/>
  <img src="https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white" alt="Docker"/>
</p>

---

<h1 align="center">🎓 UniApp</h1>
<h3 align="center">Üniversiteler Arası Sosyal Medya Platformu</h3>

<p align="center">
  <i>Türkiye'deki üniversite öğrencilerini bir araya getiren, güvenli ve etkileşimli sosyal platform.</i>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Durum-Aktif%20Geliştirme-brightgreen?style=flat-square" alt="Status"/>
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-blue?style=flat-square" alt="Platform"/>
  <img src="https://img.shields.io/badge/Mimari-Microservices-orange?style=flat-square" alt="Architecture"/>
  <img src="https://img.shields.io/badge/Lisans-Özel-red?style=flat-square" alt="License"/>
</p>

---

## 📋 İçindekiler

- [🔍 Proje Hakkında](#-proje-hakkında)
- [✨ Özellikler](#-özellikler)
- [🏗️ Mimari](#️-mimari)
- [📱 Uygulama Ekranları](#-uygulama-ekranları)
- [🔐 Kimlik Doğrulama](#-kimlik-doğrulama)
- [🏠 Ana Sayfa & Akış](#-ana-sayfa--akış)
- [🔎 Keşfet](#-keşfet)
- [✏️ İçerik Oluşturma](#️-içerik-oluşturma)
- [👤 Profil](#-profil)
- [🏆 Oyunlaştırma](#-oyunlaştırma)
- [📖 Hikayeler](#-hikayeler)
- [💬 Sohbet](#-sohbet)
- [🏛️ Kulüpler & Etkinlikler](#️-kulüpler--etkinlikler)
- [⚙️ Teknik Altyapı](#️-teknik-altyapı)
- [🗄️ Veritabanı Şeması](#️-veritabanı-şeması)
- [🚀 Kurulum & Çalıştırma](#-kurulum--çalıştırma)
- [📊 API Endpoints](#-api-endpoints)
- [🛡️ Güvenlik](#️-güvenlik)
- [🗺️ Yol Haritası](#️-yol-haritası)

---

## 🔍 Proje Hakkında

**UniApp**, Türkiye'deki üniversite öğrencileri için tasarlanmış kapsamlı bir sosyal medya platformudur. Öğrenciler `.edu.tr` uzantılı e-posta adresleriyle doğrulama yaparak kendi üniversitelerindeki ve diğer üniversitelerdeki öğrencilerle etkileşimde bulunabilirler.

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│     🎓  U N I A P P                                        │
│     ─────────────────                                       │
│                                                             │
│     "Üniversiteler Arası Sosyal Platform"                   │
│                                                             │
│     📧 E-posta ile OTP Doğrulama                           │
│     🏫 Üniversite Bağlama (.edu.tr)                        │
│     📱 Gönderi, Hikaye, Blog Paylaşımı                     │
│     🏛️ Kulüp ve Etkinlik Yönetimi                          │
│     🏆 Rozetler ve Liderlik Tablosu                        │
│     💬 Gerçek Zamanlı Mesajlaşma                            │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 🎯 Temel Değer Önerileri

| Özellik | Açıklama |
|:---:|:---|
| 🔒 **Güvenli Doğrulama** | E-posta OTP ve `.edu.tr` üniversite doğrulaması |
| 🏫 **İki Katmanlı Akış** | Üniversite içi ve üniversiteler arası içerik |
| 🎮 **Oyunlaştırma** | Puan, rozet ve seviye sistemi ile motivasyon |
| 🌐 **15 Üniversite** | Türkiye'nin önde gelen üniversiteleri desteği |
| ⚡ **Microservices** | Ölçeklenebilir ve yüksek performanslı altyapı |

---

## ✨ Özellikler

### 🗂️ Özellik Haritası

```
UniApp
├── 🔐 Kimlik Doğrulama
│   ├── E-posta OTP Giriş/Kayıt
│   ├── Üniversite E-posta Bağlama
│   └── JWT Token Yönetimi
│
├── 🏠 Ana Sayfa
│   ├── Üniversite İçi Akış
│   ├── Üniversiteler Arası Akış
│   ├── Hikaye Bant
│   └── Öne Çıkan İçerikler
│
├── 📝 İçerik
│   ├── Tweet (Kısa Metin)
│   ├── Fotoğraflı Gönderi
│   ├── Blog Yazısı
│   └── 24 Saat Hikaye
│
├── 💬 Sohbet
│   ├── Direkt Mesajlaşma
│   ├── Grup Sohbetleri
│   └── Arama Özelliği
│
├── 🏛️ Topluluk
│   ├── Kulüp Oluşturma & Yönetim
│   ├── Etkinlik Planlama
│   └── Üyelik Sistemi
│
├── 👤 Profil
│   ├── Profil Düzenleme
│   ├── Fotoğraf Yükleme
│   └── Gönderi Arşivi
│
├── 🏆 Oyunlaştırma
│   ├── Puan Sistemi
│   ├── 5 Farklı Rozet
│   ├── Seviye Atlama
│   └── Liderlik Tablosu
│
└── 🔔 Bildirimler
    └── Aktivite Akışı
```

---

## 🏗️ Mimari

### 📐 Sistem Mimarisi (Genel Bakış)

```
┌──────────────────────────────────────────────────────────────────────┐
│                         📱 Flutter Mobil Uygulama                    │
│                      (GetX State Management)                         │
│  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐   │
│  │ Auth │ │ Feed │ │Create│ │ Chat │ │ Club │ │Event │ │Profil│   │
│  └──┬───┘ └──┬───┘ └──┬───┘ └──┬───┘ └──┬───┘ └──┬───┘ └──┬───┘   │
│     │        │        │        │        │        │        │         │
│  ┌──┴────────┴────────┴────────┴────────┴────────┴────────┴──┐      │
│  │              Dio HTTP Client + Interceptors                │      │
│  │           (Auto Token Refresh, Error Handling)             │      │
│  └────────────────────────┬───────────────────────────────────┘      │
└───────────────────────────┼──────────────────────────────────────────┘
                            │ HTTPS/REST
                            ▼
┌───────────────────────────────────────────────────────────────────────┐
│                     🌐 API Gateway (:8000)                            │
│                   ┌───────────────────┐                               │
│                   │    Fiber Router    │                               │
│                   │   CORS + Logging   │                               │
│                   └─────────┬─────────┘                               │
│              ┌──────────────┼──────────────┐                          │
│              ▼              ▼              ▼                           │
│  ┌───────────────┐ ┌──────────────┐ ┌──────────────┐                 │
│  │  /api/v1/auth │ │ /api/v1/user │ │/api/v1/content│                │
│  │  /api/v1/club │ │/api/v1/event │ │              │                 │
│  └───────┬───────┘ └──────┬───────┘ └──────┬───────┘                 │
└──────────┼────────────────┼────────────────┼──────────────────────────┘
           ▼                ▼                ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    🔧 Go Microservices                               │
│                                                                      │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌────────┐│
│  │   Auth   │  │   User   │  │ Content  │  │   Club   │  │ Event  ││
│  │  :8001   │  │  :8002   │  │  :8003   │  │  :8004   │  │ :8005  ││
│  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────┬─────┘  └───┬────┘│
│       │              │              │              │             │    │
└───────┼──────────────┼──────────────┼──────────────┼─────────────┼───┘
        ▼              ▼              ▼              ▼             ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      🗄️ Veri Katmanı                                 │
│                                                                      │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────┐  ┌────────────┐  │
│  │ 🐘 PostgreSQL│  │ 🍃 MongoDB   │  │ 🔴 Redis │  │ 📦 MinIO   │  │
│  │    :5432     │  │   :27017     │  │   :6379  │  │ :9000/9001 │  │
│  │  İlişkisel   │  │   Doküman    │  │  Önbellek │  │  Dosya     │  │
│  │   Veriler    │  │   Depolama   │  │  & OTP   │  │  Depolama  │  │
│  └──────────────┘  └──────────────┘  └──────────┘  └────────────┘  │
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
```

### 📂 Frontend Mimari (Feature-First)

```
univercity/lib/
│
├── 🚀 main.dart                    # Uygulama giriş noktası
├── 🧭 nav.dart                     # Alt navigasyon çubuğu
│
├── 📁 core/                        # Çekirdek altyapı
│   ├── api/
│   │   └── api_client.dart         # Dio HTTP istemci + interceptors
│   ├── auth/
│   │   └── auth_manager.dart       # Token yönetimi
│   ├── cache/
│   │   └── cache_manager.dart      # Hive yerel depolama
│   └── di/
│       └── initial_binding.dart    # GetX bağımlılık enjeksiyonu
│
├── 📁 features/                    # Özellik modülleri
│   ├── 🔐 auth/                   # Kimlik doğrulama
│   │   ├── bindings/
│   │   ├── controllers/
│   │   ├── screens/
│   │   │   ├── welcome_screen.dart
│   │   │   ├── email_auth_screen.dart
│   │   │   ├── otp_screen.dart
│   │   │   └── university_link_screen.dart
│   │   └── services/
│   │
│   ├── 🏠 feed/                   # Ana akış
│   ├── 🔎 explore/                # Keşfet
│   ├── ✏️ create/                  # İçerik oluşturma
│   ├── 👤 profile/                # Profil
│   ├── 💬 chat/                   # Mesajlaşma
│   ├── 🏛️ clubs/                  # Kulüpler
│   ├── 📖 blog/                   # Blog
│   ├── 📸 story/                  # Hikayeler
│   ├── 🔔 activity/              # Bildirimler
│   ├── 💬 comments/              # Yorumlar
│   ├── 🏆 gamification/          # Oyunlaştırma
│   └── ⚙️ settings/              # Ayarlar
│
├── 📁 routes/                     # Rota tanımları
│   ├── app_routes.dart            # 21 farklı rota
│   └── app_pages.dart             # GetX sayfa bağlamaları
│
└── 📁 shared/                     # Paylaşılan bileşenler
    ├── models/
    │   └── user_model.dart        # AppUser & University modelleri
    └── widgets/
        └── hamburger_menu.dart    # Yan menü drawer
```

### 🔧 Backend Mimari (Clean Architecture)

```
backend/
│
├── 🌐 gateway/                    # API Gateway (:8000)
│   ├── cmd/main.go                # Gateway giriş noktası
│   └── internal/
│       ├── middleware/             # CORS, Logging
│       └── routes/                # Rota yönlendirme
│
├── 📁 services/
│   ├── 🔐 auth/    (:8001)       # OTP, JWT Token
│   ├── 👤 user/    (:8002)       # Kullanıcı profilleri
│   ├── 📝 content/ (:8003)       # Gönderi & içerik
│   ├── 🏛️ club/    (:8004)       # Kulüp yönetimi
│   └── 📅 event/   (:8005)       # Etkinlik yönetimi
│
│   Her servis yapısı:
│   └── service/
│       ├── cmd/main.go            # Servis giriş noktası
│       └── internal/
│           ├── domain/            # İş mantığı & entity'ler
│           ├── handler/           # HTTP istek işleyicileri
│           └── repository/        # Veri erişim katmanı
│
├── 📁 pkg/                        # Paylaşılan paketler
│   ├── db/                        # Veritabanı yardımcıları
│   ├── jwt/                       # JWT token işlemleri
│   └── middleware/                # Ortak middleware'ler
│
└── 📁 migrations/                 # SQL şema göçleri
    ├── 001_init.sql               # Temel tablolar
    ├── 002_sprint2.sql            # Sprint 2 genişletmeleri
    └── 003_sprint3.sql            # Sprint 3 genişletmeleri
```

---

## 📱 Uygulama Ekranları

### 🧭 Navigasyon Yapısı

```
┌─────────────────────────────────────────────┐
│              📱 UniApp                       │
│                                             │
│  ┌─ ☰ Hamburger Menü ──────────────────┐   │
│  │  👤 Kullanıcı Bilgileri              │   │
│  │  ────────────────────                │   │
│  │  🏫 Üniversite İçi      ◀── Aktif   │   │
│  │  🌐 Üniversiteler Arası             │   │
│  │  ────────────────────                │   │
│  │  🔖 Kaydedilenler                   │   │
│  │  🏛️ Kulüpler                        │   │
│  │  📅 Etkinlikler                      │   │
│  │  ────────────────────                │   │
│  │  ⚙️ Ayarlar                          │   │
│  │  🚪 Çıkış Yap                       │   │
│  └──────────────────────────────────────┘   │
│                                             │
│  ┌──────────────────────────────────────┐   │
│  │                                      │   │
│  │         [Ekran İçeriği]              │   │
│  │                                      │   │
│  └──────────────────────────────────────┘   │
│                                             │
│  ┌──────────────────────────────────────┐   │
│  │  🏠    🔎    ➕    ❤️    👤          │   │
│  │  Ana   Keşf  Oluş  Aktv  Profil     │   │
│  └──────────────────────────────────────┘   │
└─────────────────────────────────────────────┘
```

---

## 🔐 Kimlik Doğrulama

### Hoş Geldin Ekranı

```
┌─────────────────────────────────────────┐
│                                         │
│                                         │
│                                         │
│              🎓                          │
│           UniApp                        │
│                                         │
│    "Üniversiteler arası sosyal          │
│          platform"                      │
│                                         │
│                                         │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │         ◼ Kayıt Ol              │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │         ◻ Giriş Yap             │    │
│  └─────────────────────────────────┘    │
│                                         │
│    E-posta veya Gmail ile devam et     │
│                                         │
└─────────────────────────────────────────┘
```

### Kimlik Doğrulama Akışı

```
┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐
│          │     │          │     │          │     │          │
│  Hoş     │────▶│  E-posta │────▶│   OTP    │────▶│ Üniversite│
│ Geldin   │     │  Girişi  │     │ Doğrulama│     │  Bağlama  │
│          │     │          │     │          │     │          │
└──────────┘     └──────────┘     └──────────┘     └──────────┘
                      │                │                │
                      ▼                ▼                ▼
                 ┌─────────┐    ┌──────────┐    ┌──────────────┐
                 │ 📧 OTP  │    │ ✅ Token │    │ 🏫 .edu.tr  │
                 │ Gönder  │    │ Üret     │    │  Doğrulama   │
                 └─────────┘    └──────────┘    └──────────────┘
```

### E-posta Doğrulama Ekranı

```
┌─────────────────────────────────────────┐
│  ←                                      │
│                                         │
│  Hesabınıza giriş yapın                │
│  veya yeni hesap oluşturun             │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  📧 ornek@university.edu.tr    │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │ ✅ İstanbul Teknik Üniversitesi │    │
│  │    Üniversite e-postası algılandı│   │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │       ◼ Doğrulama Kodu Gönder   │    │
│  └─────────────────────────────────┘    │
│                                         │
└─────────────────────────────────────────┘
```

### E-posta Algılama Durumları

| Durum | Görsel | Açıklama |
|:---:|:---:|:---|
| ✅ `.edu.tr` algılandı | 🟢 Yeşil kutu | Üniversite adı otomatik gösterilir |
| ⚠️ Bilinmeyen domain | 🟠 Turuncu kutu | "Bu alan adı tanınmıyor" uyarısı |
| 📧 Gmail | 🟡 Sarı kutu | "Gmail ile devam edilecek" bilgisi |

---

## 🏠 Ana Sayfa & Akış

### Üniversite İçi Akış

```
┌─────────────────────────────────────────┐
│  ☰  UniApp                    🔔        │
├─────────────────────────────────────────┤
│                                         │
│  Hikayeler                              │
│  ┌────┐ ┌────┐ ┌────┐ ┌────┐ ┌────┐   │
│  │ 🟣 │ │ 🟣 │ │ ⚪ │ │ 🟣 │ │ 🟣 │   │
│  │    │ │    │ │    │ │    │ │    │   │
│  │Ayşe│ │Mert│ │Elif│ │Can │ │Sude│   │
│  └────┘ └────┘ └────┘ └────┘ └────┘   │
│   ◀──────────────────────────────▶      │
│─────────────────────────────────────────│
│  ┌─────────────────────────────────┐    │
│  │ 👤 @ahmet_yilmaz     • 2s      │    │
│  │ ────────────────────────        │    │
│  │ Bugün kütüphanede harika bir    │    │
│  │ çalışma ortamı vardı! 📚       │    │
│  │                                 │    │
│  │ ┌─────────────────────────┐     │    │
│  │ │      📷 Fotoğraf        │     │    │
│  │ │                         │     │    │
│  │ └─────────────────────────┘     │    │
│  │                                 │    │
│  │ #kütüphane #çalışma            │    │
│  │                                 │    │
│  │  ❤️ 12   💬 3   🔖             │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │ 👤 @zeynep_k           • 1h    │    │
│  │ ────────────────────────        │    │
│  │ Kampüste yeni açılan kafe      │    │
│  │ çok güzel olmuş ☕              │    │
│  │                                 │    │
│  │ ┌──────────┐ ┌──────────┐      │    │
│  │ │  📷 1    │ │  📷 2    │      │    │
│  │ └──────────┘ └──────────┘      │    │
│  │ ┌──────────┐ ┌──────────┐      │    │
│  │ │  📷 3    │ │  📷 4    │      │    │
│  │ └──────────┘ └──────────┘      │    │
│  │                                 │    │
│  │  ❤️ 45   💬 8   🔖             │    │
│  └─────────────────────────────────┘    │
│                                         │
│  🏠    🔎    ➕    ❤️    👤            │
└─────────────────────────────────────────┘
```

### Üniversiteler Arası Akış

```
┌─────────────────────────────────────────┐
│  ☰  UniApp                    🔔        │
├─────────────────────────────────────────┤
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  ⭐ ÖNE ÇIKAN                   │    │
│  │  ──────────────                  │    │
│  │  🎓 Üniversiteler arası         │    │
│  │     etkinlikler                  │    │
│  │              ▶                   │    │
│  │  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓ │    │
│  │      (Mavi Gradient Arka Plan)   │    │
│  └─────────────────────────────────┘    │
│                                         │
│  📌 GÜNDEM                              │
│  ─────────                              │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │ 👤 @tech_student    📘blog • 3h│    │
│  │ ────────────────────────        │    │
│  │ Yapay Zeka ve Üniversite       │    │
│  │ Hayatı Üzerine Düşünceler...   │    │
│  │                                 │    │
│  │  ❤️ 128  💬 24  🔖             │    │
│  └─────────────────────────────────┘    │
│                                         │
│  🏠    🔎    ➕    ❤️    👤            │
└─────────────────────────────────────────┘
```

### Hikaye Görüntüleme

```
┌─────────────────────────────────────────┐
│ ▓▓▓▓▓░░░░░  ▓▓▓░░░░░░  ░░░░░░░░░░    │  ◀─ İlerleme çubukları
│                                         │
│  👤 @ayse_d        2s önce        ✕    │
│  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░    │
│  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░    │
│  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░    │
│  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░    │
│  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░    │
│  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░    │
│  ░░░░░░░░📷 TAM EKRAN GÖRSEL ░░░░░░░  │
│  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░    │
│  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░    │
│  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░    │
│  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░    │
│  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░    │
│  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░    │
│                                         │
│  ◀ Geri │           │ İleri ▶          │
│         │  (Dokunma  │                  │
│         │   Alanları)│                  │
│                                         │
│  ░░░░░░░░░░░ Gradient ░░░░░░░░░░░░░   │
│  👤 @ayse_d                             │
└─────────────────────────────────────────┘
```

### Hikaye Halkası Stilleri

```
  İzlenmemiş              İzlenmiş
  ┌────────┐             ┌────────┐
  │ 🟣🟠  │             │ ⚪⚫  │
  │ ┌────┐ │             │ ┌────┐ │
  │ │ 👤 │ │             │ │ 👤 │ │
  │ └────┘ │             │ └────┘ │
  │ 🟠🟣  │             │ ⚫⚪  │
  └────────┘             └────────┘
  Pembe-Turuncu           Gri
  Gradient                Gradient
```

---

## 🔎 Keşfet

```
┌─────────────────────────────────────────┐
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  🔍 Kullanıcı ara...            │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ─────────────────────────────────      │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │ 👤 Ayşe Demir                   │    │
│  │    @ayse_d    🏫 İTÜ            │    │
│  ├─────────────────────────────────┤    │
│  │ 👤 Mert Kaya                    │    │
│  │    @mert_k    🏫 ODTÜ           │    │
│  ├─────────────────────────────────┤    │
│  │ 👤 Elif Yıldız                  │    │
│  │    @elif_y    🏫 Boğaziçi       │    │
│  ├─────────────────────────────────┤    │
│  │ 👤 Can Öztürk                   │    │
│  │    @can_oz    🏫 Hacettepe      │    │
│  ├─────────────────────────────────┤    │
│  │ 👤 Sude Arslan                  │    │
│  │    @sude_a    🏫 Bilkent        │    │
│  └─────────────────────────────────┘    │
│                                         │
│                                         │
│  🏠    🔎    ➕    ❤️    👤            │
└─────────────────────────────────────────┘
```

### Keşfet Durumları

```
  Başlangıç               Sonuç Yok               Sonuçlar
┌──────────────┐    ┌──────────────┐    ┌──────────────────┐
│              │    │              │    │ 🔍 "mert"        │
│     🔍      │    │     😔      │    │                  │
│   Keşfet    │    │  Sonuç yok  │    │  👤 Mert Kaya    │
│ Kullanıcıları│    │ Tekrar ara  │    │  @mert_k 🏫 ODTÜ│
│     ara      │    │             │    │                  │
│              │    │             │    │  👤 Mert Can     │
└──────────────┘    └──────────────┘    │  @mertc 🏫 İTÜ  │
                                        └──────────────────┘
```

---

## ✏️ İçerik Oluşturma

### İçerik Türleri

```
┌─────────────────────────────────────────┐
│  ←  Yeni İçerik                         │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  📝 Tweet                      ▶│    │
│  │  Kısa metin paylaşımı           │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  📷 Fotoğraf              🔒   │    │
│  │  Fotoğraflı gönderi (Yakında)   │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  📖 Blog                  🔒   │    │
│  │  Uzun blog yazısı (Yakında)     │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │  🎥 Video                 🔒   │    │
│  │  Video paylaşımı (Yakında)      │    │
│  └─────────────────────────────────┘    │
│                                         │
│  🏠    🔎    ➕    ❤️    👤            │
└─────────────────────────────────────────┘
```

### Tweet Oluşturma

```
┌─────────────────────────────────────────┐
│  ────────────── (Sürükle)               │
│                                         │
│  Yeni Gönderi              [Paylaş 🔵] │
│  ───────────────────────────────────    │
│                                         │
│  👤 Ahmet Yılmaz                       │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │                                 │    │
│  │  Ne düşünüyorsun?              │    │
│  │                                 │    │
│  │                                 │    │
│  │                                 │    │
│  │                                 │    │
│  └─────────────────────────────────┘    │
│                                         │
│  Paylaşım Kapsamı:                     │
│  ┌──────────────┐ ┌──────────────┐     │
│  │ 🏫 Üniversite│ │ 🌐 Herkes   │     │
│  │    İçi  ✓    │ │              │     │
│  └──────────────┘ └──────────────┘     │
│                                         │
└─────────────────────────────────────────┘
```

---

## 👤 Profil

```
┌─────────────────────────────────────────┐
│  ←  Profil                       ⚙️    │
│                                         │
│              ┌──────┐                   │
│              │  👤  │                   │
│              │  ✏️  │                   │
│              └──────┘                   │
│                                         │
│           Ahmet Yılmaz                  │
│         🏆 Seviye 3 - Aktif             │
│           @ahmet_yilmaz                 │
│                                         │
│    "Bilgisayar Mühendisliği 3. sınıf"  │
│       🏫 İstanbul Teknik Üniversitesi   │
│                                         │
│  ┌──────────┬──────────┬──────────┐     │
│  │    42    │    128   │    15    │     │
│  │ Takipçi  │ Takip    │ Gönderi  │     │
│  └──────────┴──────────┴──────────┘     │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │         Profili Düzenle         │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌ 🏆 Oyunlaştırma ───────────────┐    │
│  │                                 │    │
│  │  🎖️ Seviye 3        450 / 600  │    │
│  │  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓░░░░░░░░░░   │    │
│  │  "Sonraki seviyeye 150 puan"   │    │
│  │                                 │    │
│  └─────────────────────────────────┘    │
│                                         │
│  📝 Gönderilerim                        │
│  ─────────────                          │
│  ┌─────────────────────────────────┐    │
│  │ Bugün harika bir gün... ❤️ 12  │    │
│  └─────────────────────────────────┘    │
│  ┌─────────────────────────────────┐    │
│  │ Yeni proje başladık! ❤️ 8     │    │
│  └─────────────────────────────────┘    │
│                                         │
│  🏠    🔎    ➕    ❤️    👤            │
└─────────────────────────────────────────┘
```

---

## 🏆 Oyunlaştırma

### Rozet Sistemi

```
┌─────────────────────────────────────────┐
│  ←  Rozetler                            │
│                                         │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐│
│  │   📝     │ │   🦋     │ │   📅     ││
│  │          │ │          │ │          ││
│  │  İlk     │ │ Sosyal   │ │ Etkinlik ││
│  │  Post    │ │ Kelebek  │ │  Gurusu  ││
│  │  ✅      │ │  3/10    │ │   0/5    ││
│  └──────────┘ └──────────┘ └──────────┘│
│                                         │
│  ┌──────────┐ ┌──────────┐             │
│  │   🏛️     │ │   ⭐     │             │
│  │          │ │          │             │
│  │  Kulüp   │ │ Popüler  │             │
│  │ Kurucusu │ │          │             │
│  │   0/1    │ │  12/50   │             │
│  └──────────┘ └──────────┘             │
│                                         │
└─────────────────────────────────────────┘
```

### Rozetler Detayı

| Rozet | İkon | Koşul | Açıklama |
|:---:|:---:|:---:|:---|
| 📝 **İlk Post** | Yazı | 1 gönderi | İlk gönderinizi paylaştınız! |
| 🦋 **Sosyal Kelebek** | Kelebek | 10 takip | 10 kişiyi takip ettiniz |
| 📅 **Etkinlik Gurusu** | Takvim | 5 etkinlik | 5 etkinliğe katıldınız |
| 🏛️ **Kulüp Kurucusu** | Bina | 1 kulüp | Bir kulüp kurdunuz |
| ⭐ **Popüler** | Yıldız | 50 beğeni | 50 beğeni topladınız |

### Liderlik Tablosu

```
┌─────────────────────────────────────────┐
│  ←  Liderlik Tablosu                    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │     🏆 SIRALAMA                 │    │
│  │   ▓▓▓▓▓ Altın Gradient ▓▓▓▓▓   │    │
│  │                                 │    │
│  │          🏆                     │    │
│  │        ┌────┐                   │    │
│  │   ┌────┤ 1. ├────┐             │    │
│  │   │ 2. │    │ 3. │             │    │
│  │   │    │👤  │    │             │    │
│  │   │👤  │Ayşe│👤  │             │    │
│  │   │Mert│2500│Elif│             │    │
│  │   │1800│ pt │1200│             │    │
│  │   │ pt │    │ pt │             │    │
│  │   └────┴────┴────┘             │    │
│  │  🥇 Gold  🥈Silver 🥉Bronze   │    │
│  └─────────────────────────────────┘    │
│                                         │
│  4.  👤 Can Öztürk        980 pt       │
│  5.  👤 Sude Arslan       870 pt       │
│  6.  👤 Ali Veli          750 pt       │
│  7.  👤 Zeynep K.         680 pt       │
│  8.  👤 Burak Y.          590 pt       │
│  9.  👤 Deniz A.          450 pt       │
│  10. 👤 Merve T.          380 pt       │
│                                         │
└─────────────────────────────────────────┘
```

---

## 📖 Hikayeler

### Hikaye Yaşam Döngüsü

```
┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐
│          │     │          │     │          │     │          │
│  Oluştur │────▶│  Paylaş  │────▶│ Görüntüle│────▶│ 24 Saat  │
│   📸     │     │   📤     │     │   👁️    │     │ Sonra ❌ │
│          │     │          │     │          │     │          │
└──────────┘     └──────────┘     └──────────┘     └──────────┘
                                       │
                                       ▼
                                 ┌──────────┐
                                 │ Görüntüle│
                                 │   Takibi │
                                 │   📊     │
                                 └──────────┘
```

---

## 💬 Sohbet

### Sohbet Ekranları

```
  Sohbet Listesi          Mesajlaşma             Grup Sohbeti
┌──────────────┐    ┌──────────────────┐    ┌──────────────────┐
│ 💬 Mesajlar  │    │ ← @ayse_d    📞 │    │ ← 🏛️ CS Kulüp 👥│
│              │    │                  │    │                  │
│ 👤 Ayşe  2dk│    │ ┌──────────┐    │    │ 👤Mert: Merhaba  │
│  "Merhaba!"  │    │ │ Merhaba! │    │    │                  │
│              │    │ └──────────┘    │    │    ┌──────────┐  │
│ 👤 Mert  1sa│    │                  │    │    │Selam!    │  │
│  "Toplantı.."│    │    ┌──────────┐ │    │    └──────────┘  │
│              │    │    │Nasılsın? │ │    │                  │
│ 🏛️ CS Klüp 3dk│    │    └──────────┘ │    │ 👤Elif: Toplantı│
│  "Toplantı.."│    │                  │    │  ne zaman?       │
│              │    │ ┌──────────┐    │    │                  │
│ 👤 Elif  2sa│    │ │ İyiyim!  │    │    │                  │
│  "Proje.."   │    │ └──────────┘    │    │                  │
│              │    │                  │    │                  │
│              │    │ ┌────────────┐   │    │ ┌────────────┐   │
│              │    │ │ Mesaj yaz..│   │    │ │ Mesaj yaz..│   │
│              │    │ └────────────┘   │    │ └────────────┘   │
└──────────────┘    └──────────────────┘    └──────────────────┘
```

---

## 🏛️ Kulüpler & Etkinlikler

### Kulüpler

```
┌─────────────────────────────────────────┐
│  ←  Kulüpler                       ➕   │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │ 🔵 Bilgisayar Topluluğu    ▶  │    │
│  │    Yazılım ve teknoloji         │    │
│  │    👥 45 üye          🟢 Üye   │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │ 🔵 Fotoğrafçılık Kulübü    ▶  │    │
│  │    Fotoğraf sanatı ve tekniği   │    │
│  │    👥 28 üye                    │    │
│  └─────────────────────────────────┘    │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │ 🔵 Münazara Kulübü         ▶  │    │
│  │    Tartışma ve hitabet          │    │
│  │    👥 32 üye          🟢 Üye   │    │
│  └─────────────────────────────────┘    │
│                                         │
└─────────────────────────────────────────┘
```

### Kulüp Detay

```
┌─────────────────────────────────────────┐
│  ←                                      │
│                                         │
│              🔵                          │
│     Bilgisayar Topluluğu               │
│         👥 45 Üye                       │
│                                         │
│  ┌─────────────────────────────────┐    │
│  │       ◼ Üyelikten Ayrıl 🔴     │    │
│  └─────────────────────────────────┘    │
│                                         │
│  📋 Hakkında                            │
│  ─────────                              │
│  Yazılım geliştirme, yapay zeka ve     │
│  teknoloji alanında etkinlikler         │
│  düzenleyen topluluk.                   │
│                                         │
│  👥 Üyeler                              │
│  ────────                               │
│  👤 Ahmet Yılmaz      @ahmet_y         │
│  👤 Ayşe Demir        @ayse_d          │
│  👤 Mert Kaya         @mert_k          │
│  👤 Elif Yıldız       @elif_y          │
│  ...                                    │
│                                         │
└─────────────────────────────────────────┘
```

---

## ⚙️ Teknik Altyapı

### 🐳 Docker Compose Servisleri

```
┌─────────────────────────────────────────────────────────────┐
│                    Docker Compose Altyapısı                   │
│                                                               │
│  ┌─────────────────── Veritabanları ──────────────────────┐  │
│  │                                                         │  │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐    │  │
│  │  │ 🐘 Postgres │  │ 🍃 MongoDB  │  │ 🔴 Redis    │    │  │
│  │  │    :5432    │  │   :27017    │  │   :6379     │    │  │
│  │  │  İlişkisel  │  │  Doküman    │  │  Önbellek   │    │  │
│  │  └─────────────┘  └─────────────┘  └─────────────┘    │  │
│  │                                                         │  │
│  │  ┌─────────────┐                                       │  │
│  │  │ 📦 MinIO    │                                       │  │
│  │  │ :9000/:9001 │                                       │  │
│  │  │ Dosya Dep.  │                                       │  │
│  │  └─────────────┘                                       │  │
│  └─────────────────────────────────────────────────────────┘  │
│                                                               │
│  ┌─────────────────── Servisler ─────────────────────────┐   │
│  │                                                        │   │
│  │  ┌────────┐ ┌────────┐ ┌────────┐ ┌──────┐ ┌──────┐  │   │
│  │  │🔐 Auth │ │👤 User │ │📝 Cont.│ │🏛️Club│ │📅Evnt│  │   │
│  │  │ :8001  │ │ :8002  │ │ :8003  │ │:8004 │ │:8005 │  │   │
│  │  └────────┘ └────────┘ └────────┘ └──────┘ └──────┘  │   │
│  │                                                        │   │
│  │  ┌──────────────────────────────────────────────┐     │   │
│  │  │          🌐 API Gateway (:8000)               │     │   │
│  │  │         Fiber + CORS + Logging                │     │   │
│  │  └──────────────────────────────────────────────┘     │   │
│  └────────────────────────────────────────────────────────┘   │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

### 📊 Port Haritası

| Port | Servis | Teknoloji | Açıklama |
|:---:|:---:|:---:|:---|
| `5432` | 🐘 PostgreSQL | PostgreSQL 15 | Ana ilişkisel veritabanı |
| `27017` | 🍃 MongoDB | MongoDB 7 | Doküman depolama |
| `6379` | 🔴 Redis | Redis 7 | Önbellek & OTP deposu |
| `9000` | 📦 MinIO (API) | MinIO | S3-uyumlu dosya depolama |
| `9001` | 📦 MinIO (UI) | MinIO | Yönetim paneli |
| `8000` | 🌐 Gateway | Go/Fiber | API yönlendirici |
| `8001` | 🔐 Auth | Go/Fiber | Kimlik doğrulama servisi |
| `8002` | 👤 User | Go/Fiber | Kullanıcı profil servisi |
| `8003` | 📝 Content | Go/Fiber | İçerik yönetim servisi |
| `8004` | 🏛️ Club | Go/Fiber | Kulüp yönetim servisi |
| `8005` | 📅 Event | Go/Fiber | Etkinlik yönetim servisi |

### 📚 Teknoloji Yığını

```
┌─────────────────────────────────────────────────────────────┐
│                        TEKNOLOJİ YIĞINI                      │
├──────────────────────────┬──────────────────────────────────┤
│      📱 FRONTEND         │         🔧 BACKEND               │
├──────────────────────────┼──────────────────────────────────┤
│                          │                                   │
│  Flutter 3.x             │  Go 1.21+                        │
│  Dart                    │  Fiber (Web Framework)           │
│  GetX (State Mgmt)       │  GORM (ORM)                     │
│  Dio (HTTP)              │  JWT Authentication              │
│  Hive (Local DB)         │  Clean Architecture              │
│  Secure Storage          │  Microservices                   │
│  CachedNetworkImage      │                                   │
│  StoryView               │  PostgreSQL 15                   │
│  EmojiPicker             │  MongoDB 7                       │
│  Pinput (OTP)            │  Redis 7                         │
│                          │  MinIO (S3)                      │
│  Material Design 3       │  Docker Compose                  │
│                          │                                   │
└──────────────────────────┴──────────────────────────────────┘
```

---

## 🗄️ Veritabanı Şeması

### 📊 Entity-Relationship Diyagramı

```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│ universities │     │    users     │     │    posts     │
├──────────────┤     ├──────────────┤     ├──────────────┤
│ id           │◄────│ university_id│     │ id           │
│ name         │     │ id           │◄────│ user_id      │
│ domain       │     │ email        │     │ content      │
│ city         │     │ display_name │     │ post_type    │
│ logo_url     │     │ username     │     │ scope        │
│ is_active    │     │ avatar_url   │     │ media_urls   │
└──────────────┘     │ bio          │     │ tags         │
                     │ role         │     │ like_count   │
                     │ level        │     │ comment_count│
                     │ points       │     │ created_at   │
                     └──────┬───────┘     └──────────────┘
                            │
              ┌─────────────┼─────────────┐
              ▼             ▼             ▼
        ┌──────────┐ ┌──────────┐ ┌──────────────┐
        │ follows  │ │ stories  │ │ user_points  │
        ├──────────┤ ├──────────┤ ├──────────────┤
        │follower  │ │ id       │ │ user_id      │
        │following │ │ user_id  │ │ points       │
        └──────────┘ │ media_url│ │ level        │
                     │ expires  │ │ level_name   │
                     └──────────┘ └──────────────┘

        ┌──────────┐ ┌──────────┐ ┌──────────────┐
        │  clubs   │ │  events  │ │   badges     │
        ├──────────┤ ├──────────┤ ├──────────────┤
        │ id       │ │ id       │ │ id           │
        │ name     │ │ title    │ │ name         │
        │ desc     │ │ desc     │ │ description  │
        │ owner_id │ │ date     │ │ icon         │
        │ univ_id  │ │ location │ │ condition    │
        └──────────┘ │ club_id  │ │ threshold    │
                     └──────────┘ └──────────────┘
```

### 🏫 Desteklenen Üniversiteler (15)

```
┌────────────────────────────────────────────────────────────────┐
│  🏫 DESTEKLENEN ÜNİVERSİTELER                                  │
├────┬──────────────────────────────┬───────────┬────────────────┤
│ #  │ Üniversite                   │ Şehir     │ Domain         │
├────┼──────────────────────────────┼───────────┼────────────────┤
│ 1  │ İstanbul Teknik Üniversitesi │ İstanbul  │ itu.edu.tr     │
│ 2  │ Boğaziçi Üniversitesi        │ İstanbul  │ boun.edu.tr    │
│ 3  │ ODTÜ                         │ Ankara    │ metu.edu.tr    │
│ 4  │ Hacettepe Üniversitesi       │ Ankara    │ hacettepe.edu.tr│
│ 5  │ Bilkent Üniversitesi         │ Ankara    │ bilkent.edu.tr │
│ 6  │ Koç Üniversitesi             │ İstanbul  │ ku.edu.tr      │
│ 7  │ Sabancı Üniversitesi         │ İstanbul  │ sabanciuniv... │
│ 8  │ Yıldız Teknik Üniversitesi   │ İstanbul  │ yildiz.edu.tr  │
│ 9  │ Galatasaray Üniversitesi     │ İstanbul  │ gsu.edu.tr     │
│ 10 │ Marmara Üniversitesi         │ İstanbul  │ marmara.edu.tr │
│ 11 │ Ege Üniversitesi             │ İzmir     │ ege.edu.tr     │
│ 12 │ Dokuz Eylül Üniversitesi     │ İzmir     │ deu.edu.tr     │
│ 13 │ Ankara Üniversitesi          │ Ankara    │ ankara.edu.tr  │
│ 14 │ Gazi Üniversitesi            │ Ankara    │ gazi.edu.tr    │
│ 15 │ İstanbul Üniversitesi        │ İstanbul  │ istanbul.edu.tr│
└────┴──────────────────────────────┴───────────┴────────────────┘
```

---

## 🚀 Kurulum & Çalıştırma

### Ön Koşullar

```
┌─────────────────────────────────────────────────────────────┐
│  ✅ GEREKSİNİMLER                                           │
│                                                              │
│  📱 Frontend:                                                │
│     • Flutter SDK 3.x+                                       │
│     • Dart SDK                                               │
│     • Android Studio / Xcode                                 │
│     • Android Emulator / iOS Simulator                       │
│                                                              │
│  🔧 Backend:                                                 │
│     • Go 1.21+                                               │
│     • Docker & Docker Compose                                │
│                                                              │
│  🗄️ Altyapı:                                                 │
│     • Docker Desktop                                         │
│     • 4GB+ RAM (Docker için)                                 │
└─────────────────────────────────────────────────────────────┘
```

### 1️⃣ Altyapıyı Başlat

```bash
# Proje kök dizinine git
cd Univercity

# Tüm servisleri başlat (veritabanları + microservices)
docker-compose up -d

# Servislerin çalıştığını doğrula
docker-compose ps

# Logları takip et
docker-compose logs -f
```

### 2️⃣ Backend Servislerini Kontrol Et

```bash
# Health check
curl http://localhost:8000/health    # Gateway
curl http://localhost:8001/health    # Auth Service
curl http://localhost:8002/health    # User Service
```

### 3️⃣ Flutter Uygulamasını Çalıştır

```bash
# Frontend dizinine git
cd univercity

# Bağımlılıkları yükle
flutter pub get

# Uygulamayı çalıştır
flutter run

# Özel API URL ile çalıştır (fiziksel cihaz için)
flutter run --dart-define=API_BASE_URL=http://IP_ADRESINIZ:8000/api/v1
```

### 📱 Cihaz-Özel URL'ler

```
┌─────────────────────────────────────────────────────────────────┐
│  📱 CİHAZ BAZLI API URL KONFİGÜRASYONU                         │
│                                                                  │
│  ┌──────────────────┬────────────────────────────────────────┐  │
│  │ Android Emulator │ http://10.0.2.2:8000/api/v1            │  │
│  ├──────────────────┼────────────────────────────────────────┤  │
│  │ iOS Simulator    │ http://localhost:8000/api/v1            │  │
│  ├──────────────────┼────────────────────────────────────────┤  │
│  │ Fiziksel Cihaz   │ http://<YEREL_IP>:8000/api/v1          │  │
│  └──────────────────┴────────────────────────────────────────┘  │
│                                                                  │
│  💡 Fiziksel cihaz için bilgisayarınızın yerel IP adresini      │
│     kullanın (örn: 192.168.1.x)                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📊 API Endpoints

### 🔐 Auth Service (`/api/v1/auth`)

| Method | Endpoint | Açıklama | Gövde |
|:---:|:---|:---|:---|
| `POST` | `/send-otp` | OTP kodu gönder | `{ "email": "..." }` |
| `POST` | `/verify-otp` | OTP doğrula | `{ "email": "...", "code": "..." }` |
| `POST` | `/link-university` | Üniversite bağla | `{ "email": "...@edu.tr" }` |
| `POST` | `/refresh` | Token yenile | `{ "refresh_token": "..." }` |

### 👤 User Service (`/api/v1/users`)

| Method | Endpoint | Açıklama |
|:---:|:---|:---|
| `GET` | `/me` | Kullanıcı profili getir |
| `PUT` | `/me` | Profil güncelle |
| `POST` | `/me/avatar` | Profil fotoğrafı yükle |
| `GET` | `/:id` | Kullanıcı profili görüntüle |
| `POST` | `/:id/follow` | Takip et |
| `DELETE` | `/:id/follow` | Takipten çık |
| `GET` | `/search` | Kullanıcı ara |

### 📝 Content Service (`/api/v1/content`)

| Method | Endpoint | Açıklama |
|:---:|:---|:---|
| `GET` | `/posts` | Gönderi akışı |
| `POST` | `/posts` | Yeni gönderi oluştur |
| `GET` | `/posts/:id` | Gönderi detayı |
| `POST` | `/posts/:id/like` | Beğen |
| `DELETE` | `/posts/:id/like` | Beğeniyi kaldır |
| `POST` | `/posts/:id/save` | Kaydet |
| `GET` | `/posts/:id/comments` | Yorumları getir |
| `POST` | `/posts/:id/comments` | Yorum yap |
| `GET` | `/stories` | Hikayeleri getir |
| `POST` | `/stories` | Hikaye paylaş |

### 🏛️ Club Service (`/api/v1/clubs`)

| Method | Endpoint | Açıklama |
|:---:|:---|:---|
| `GET` | `/` | Kulüpleri listele |
| `POST` | `/` | Kulüp oluştur |
| `GET` | `/:id` | Kulüp detayı |
| `POST` | `/:id/join` | Kulübe katıl |
| `DELETE` | `/:id/leave` | Kulüpten ayrıl |

### 📅 Event Service (`/api/v1/events`)

| Method | Endpoint | Açıklama |
|:---:|:---|:---|
| `GET` | `/` | Etkinlikleri listele |
| `POST` | `/` | Etkinlik oluştur |
| `GET` | `/:id` | Etkinlik detayı |
| `POST` | `/:id/register` | Etkinliğe kaydol |

### 🔑 Kimlik Doğrulama

```
┌─────────────────────────────────────────────────────────────┐
│  🔑 TOKEN YÖNETİMİ                                          │
│                                                              │
│  İstek Başlığı:                                              │
│  ┌─────────────────────────────────────────────────────┐    │
│  │  Authorization: Bearer <access_token>                │    │
│  └─────────────────────────────────────────────────────┘    │
│                                                              │
│  Otomatik Yenileme Akışı:                                    │
│                                                              │
│  İstek ──▶ 401 ──▶ Refresh Token ──▶ Yeni Token ──▶ Tekrar │
│                       Gönder           Al             İstek │
│                                                              │
│  Depolama:                                                   │
│  • access_token  → Flutter Secure Storage                    │
│  • refresh_token → Flutter Secure Storage                    │
│  • Oturum bilgisi → Hive (yerel önbellek)                   │
└─────────────────────────────────────────────────────────────┘
```

---

## 🛡️ Güvenlik

### Güvenlik Katmanları

```
┌─────────────────────────────────────────────────────────────────┐
│                      🛡️ GÜVENLİK MİMARİSİ                       │
│                                                                  │
│  ┌─── 1. Katman: İstemci Güvenliği ──────────────────────────┐  │
│  │  • Flutter Secure Storage (token'lar şifreli)              │  │
│  │  • HTTPS iletişim                                          │  │
│  │  • Otomatik token yenileme                                 │  │
│  └────────────────────────────────────────────────────────────┘  │
│                                                                  │
│  ┌─── 2. Katman: API Gateway ────────────────────────────────┐  │
│  │  • CORS politikası                                         │  │
│  │  • İstek loglama                                           │  │
│  │  • Rate limiting                                           │  │
│  └────────────────────────────────────────────────────────────┘  │
│                                                                  │
│  ┌─── 3. Katman: Servis Güvenliği ───────────────────────────┐  │
│  │  • JWT Bearer token doğrulama                              │  │
│  │  • OTP e-posta doğrulama (6 haneli, süreli)               │  │
│  │  • Rol tabanlı erişim kontrolü                            │  │
│  │  • .edu.tr domain doğrulaması                             │  │
│  └────────────────────────────────────────────────────────────┘  │
│                                                                  │
│  ┌─── 4. Katman: Veri Güvenliği ─────────────────────────────┐  │
│  │  • PostgreSQL erişim kontrolü                              │  │
│  │  • Redis parola koruması                                   │  │
│  │  • MinIO erişim anahtarları                                │  │
│  │  • Docker network izolasyonu                               │  │
│  └────────────────────────────────────────────────────────────┘  │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Kullanıcı Rolleri

```
┌────────────────────────────────────────────────────────┐
│  👥 ROL HİYERARŞİSİ                                    │
│                                                         │
│  ┌──────────────┐                                      │
│  │ 🔴 super_admin│  Tam yetki, sistem yönetimi         │
│  └──────┬───────┘                                      │
│         ▼                                               │
│  ┌──────────────┐                                      │
│  │ 🟠 org_admin │  Üniversite yönetimi                 │
│  └──────┬───────┘                                      │
│         ▼                                               │
│  ┌──────────────┐                                      │
│  │ 🟢 verified  │  .edu.tr doğrulanmış öğrenci         │
│  └──────┬───────┘                                      │
│         ▼                                               │
│  ┌──────────────┐                                      │
│  │ 🔵 user      │  Temel kullanıcı (Gmail ile kayıt)  │
│  └──────────────┘                                      │
└────────────────────────────────────────────────────────┘
```

---

## 🗺️ Yol Haritası

### Sprint Geçmişi & Planlama

```
┌─────────────────────────────────────────────────────────────────┐
│                        📅 SPRINT PLANI                           │
│                                                                  │
│  ✅ Sprint 1 - Temel Altyapı                                    │
│  ├── ✅ Kullanıcı kaydı & OTP doğrulama                        │
│  ├── ✅ Üniversite e-posta bağlama                              │
│  ├── ✅ JWT token yönetimi                                      │
│  ├── ✅ Microservices altyapısı                                 │
│  └── ✅ Docker Compose kurulumu                                 │
│                                                                  │
│  ✅ Sprint 2 - Sosyal Özellikler                                │
│  ├── ✅ Ana sayfa akışı (Üniversite içi/arası)                 │
│  ├── ✅ Gönderi oluşturma (Tweet)                               │
│  ├── ✅ Beğeni & yorum sistemi                                  │
│  ├── ✅ Kullanıcı profilleri                                    │
│  ├── ✅ Takip/takipçi sistemi                                   │
│  └── ✅ Keşfet & arama                                          │
│                                                                  │
│  ✅ Sprint 3 - İleri Özellikler                                 │
│  ├── ✅ Hikaye paylaşımı (24 saat)                              │
│  ├── ✅ Kulüp yönetimi                                          │
│  ├── ✅ Etkinlik sistemi                                         │
│  ├── ✅ Oyunlaştırma (puan, rozet, liderlik)                    │
│  ├── ✅ Gönderi kaydetme                                        │
│  └── ✅ Hamburger menü & navigasyon iyileştirmesi               │
│                                                                  │
│  🔄 Sprint 4 - Gerçek Zamanlı (Devam Ediyor)                   │
│  ├── 🔄 Gerçek zamanlı mesajlaşma (WebSocket)                  │
│  ├── 🔄 Grup sohbetleri                                        │
│  ├── ⬜ Push bildirimleri                                       │
│  ├── ⬜ Fotoğraf/video gönderileri                              │
│  └── ⬜ Blog yazı editörü                                       │
│                                                                  │
│  ⬜ Sprint 5 - Gelişmiş Özellikler (Planlanan)                  │
│  ├── ⬜ Sesli/görüntülü arama                                   │
│  ├── ⬜ Gelişmiş bildirim sistemi                               │
│  ├── ⬜ İçerik moderasyonu                                      │
│  ├── ⬜ Analitik dashboard                                      │
│  └── ⬜ Performans optimizasyonları                             │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 🎨 Tasarım Sistemi

### Renk Paleti

```
┌─────────────────────────────────────────────────────────────┐
│  🎨 RENK PALETİ                                             │
│                                                              │
│  ██████  Birincil (Primary)      #000000  Siyah             │
│  ██████  İkincil (Secondary)     #1565C0  Mavi 700          │
│  ██████  Vurgu (Accent)          #1E88E5  Mavi 600          │
│  ██████  Başarı (Success)        #2E7D32  Yeşil 800         │
│  ██████  Hata (Error)            #E53935  Kırmızı 600       │
│  ██████  Uyarı (Warning)         #FF8F00  Amber 800         │
│  ██████  Arka Plan               #FFFFFF  Beyaz             │
│  ██████  Yüzey (Surface)         #FAFAFA  Gri 50            │
│  ██████  Kenarlık (Border)       #EEEEEE  Gri 200           │
│  ██████  Metin (Primary)         #212121  Gri 900            │
│  ██████  Metin (Secondary)       #757575  Gri 600            │
│                                                              │
│  Hikaye Halkası Gradientleri:                                │
│  ██████ → ██████  İzlenmemiş: Pembe → Turuncu               │
│  ██████ → ██████  İzlenmiş: Koyu Gri → Açık Gri             │
│                                                              │
│  Liderlik Madalyaları:                                       │
│  ██████  Altın    #FFD700                                    │
│  ██████  Gümüş   #C0C0C0                                    │
│  ██████  Bronz   #CD7F32                                    │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### Tipografi

```
┌─────────────────────────────────────────────────────────────┐
│  📝 TİPOGRAFİ                                               │
│                                                              │
│  Ana Font: Metropolis                                        │
│                                                              │
│  Başlık 1 ────── 26px  Bold    (Ekran başlıkları)          │
│  Başlık 2 ────── 22px  Bold    (Bölüm başlıkları)          │
│  Başlık 3 ────── 18px  Bold    (Kart başlıkları)           │
│  Gövde ────────── 14px  Regular (Ana metin)                 │
│  Alt Başlık ───── 13px  Regular (Açıklamalar)               │
│  Küçük ────────── 12px  Regular (Yardımcı metin)            │
│  Etiket ────────── 11px  Medium  (Rozetler, etiketler)      │
│  XS ──────────── 10px  Regular (Küçük bilgiler)             │
│                                                              │
│  Diğer Fontlar:                                              │
│  • Billabong (Logo/Dekoratif)                                │
│  • Pacifico (Dekoratif)                                      │
│  • Source Sans Pro (Alternatif içerik)                        │
│  • Helvetica Neue (Sistem yedek)                             │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

---

## 📁 Gönderi Kartı Anatomisi

```
┌─────────────────────────────────────────────────────────────┐
│ 📐 POST CARD BİLEŞENLERİ                                    │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐    │
│  │  ┌──┐                                               │    │
│  │  │👤│ @kullanici_adi  • 2s önce   📘blog    ⋮      │    │  ◀─ Yazar Bilgisi
│  │  └──┘                                               │    │
│  │                                                     │    │
│  │  İçerik metni burada yer alır. Satır yüksekliği    │    │  ◀─ İçerik
│  │  1.4 ile okunabilir bir görünüm sağlanır.           │    │
│  │                                                     │    │
│  │  ┌────────────────────────────────────────────┐     │    │
│  │  │                                            │     │    │
│  │  │          📷 Medya Alanı (200px)            │     │    │  ◀─ Medya
│  │  │                                            │     │    │
│  │  └────────────────────────────────────────────┘     │    │
│  │                                                     │    │
│  │  #etiket1  #etiket2  #etiket3                      │    │  ◀─ Etiketler
│  │                                                     │    │
│  │  ❤️ 12     💬 3     🔖                             │    │  ◀─ Etkileşim
│  │                                                     │    │
│  └─────────────────────────────────────────────────────┘    │
│                                                              │
│  Stil: Beyaz arka plan, 12px yuvarlatma, hafif gölge        │
│  Kenarlık: 1px gri (grey.shade100)                           │
│  Dolgu: 14px                                                 │
│  Gölge: 8px bulanıklık, 0.04 opaklık                       │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### Çoklu Medya Düzeni

```
  Tekli Görsel              Çoklu Görsel (2x2 Grid)
┌──────────────────┐     ┌──────────┬──────────┐
│                  │     │          │          │
│   Tam Genişlik   │     │  📷 1    │  📷 2    │
│     (200px)      │     │          │          │
│                  │     ├──────────┼──────────┤
└──────────────────┘     │  📷 3    │  📷 4    │
                         │          │          │
                         └──────────┴──────────┘
                            4px boşluk, 6px yuvarlatma
```

---

## 🔄 Uygulama Durumları

### Yükleme & Boş Durumlar

```
  Yükleniyor              Boş Akış              Hata Durumu
┌──────────────┐    ┌──────────────┐    ┌──────────────────┐
│              │    │              │    │                  │
│              │    │              │    │                  │
│     ⏳      │    │     📝      │    │      ⚠️         │
│  Yükleniyor  │    │   Henüz     │    │  Bir hata       │
│     ...      │    │  gönderi    │    │  oluştu         │
│              │    │    yok      │    │                  │
│              │    │             │    │  [Tekrar Dene]   │
│              │    │ [Yenile 🔄] │    │                  │
└──────────────┘    └──────────────┘    └──────────────────┘
```

---

<p align="center">
  <b>🎓 UniApp - Üniversiteleri Birleştiren Platform</b><br>
  <i>Flutter + Go Microservices + PostgreSQL + Redis + MongoDB + MinIO</i>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Made%20with-Flutter-02569B?style=flat-square&logo=flutter" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Backend-Go-00ADD8?style=flat-square&logo=go" alt="Go"/>
  <img src="https://img.shields.io/badge/DB-PostgreSQL-4169E1?style=flat-square&logo=postgresql" alt="PostgreSQL"/>
  <img src="https://img.shields.io/badge/Cache-Redis-DC382D?style=flat-square&logo=redis" alt="Redis"/>
  <img src="https://img.shields.io/badge/Storage-MinIO-C72E49?style=flat-square&logo=minio" alt="MinIO"/>
</p>

---

<p align="center">
  <sub>© 2025-2026 UniApp. Tüm hakları saklıdır.</sub>
</p>
