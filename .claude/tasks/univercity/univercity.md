# UniApp Sprint: Auth Rewrite, Logout Fix & App Consistency

**Tarih**: 2026-03-13
**Durum**: ✅ TAMAMLANDI (2026-03-14)
**Hedef**: Auth akışını baştan yazıp sağlamlaştır, çıkış butonunu düzelt, uygulamayı tutarlı hale getir.
**Sonuç**: Tüm 4 bölüm, 20+ alt görev başarıyla tamamlandı. 4 kritik bug düzeltildi. 28+ dosyada Türkçe string düzeltmesi. 3 yeni shared widget. `flutter analyze`: 0 hata.

> Detaylı rapor: `SPRINT_REPORT.md`

---

## BÖLÜM 1: Auth Akışını Baştan Yaz

Auth flow'da bilinen kritik buglar var: Worker dispose sorunu, login/register OTP ayrımı yok, session redirect çalışmıyor, university link'te geri butonu yok. Bu bölüm tüm auth'u temiz ve sağlam şekilde yeniden yapılandırır.

### 1.1 AuthController — Temiz State Machine
**Dosya**: `univercity/lib/features/auth/controllers/auth_controller.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] Auth state'i enum ile yönet: `enum AuthState { initial, checking, unauthenticated, authenticated, needsUniversityLink }`
- [ ] `Rx<AuthState> authState` ekle, tüm ekranlar buna göre hareket etsin
- [ ] `checkSession()` sırasında `authState = checking` olsun, UI buna göre loading göstersin
- [ ] `ever(authState, _onAuthStateChanged)` ile merkezi navigation yap:
  - `authenticated` → `Get.offAllNamed('/nav')`
  - `unauthenticated` → `Get.offAllNamed('/welcome')`
  - `needsUniversityLink` → `Get.offAllNamed('/university-link')`
- [ ] `sendOtp()`, `verifyOtp()`, `logout()` methodlarının hepsinde `try/catch/finally` pattern'i olsun
- [ ] `verifyOtp()` response'undan gelen `user` objesini backend'in döndüğü JSON field'larıyla tam eşleştir (snake_case → camelCase mapping)
- [ ] `ever()` listener'larını `onClose()` override'ında `worker.dispose()` ile temizle

### 1.2 AuthService — Backend Contract Alignment
**Dosya**: `univercity/lib/features/auth/services/auth_service.dart`
**Atanan**: `backend-flutter-univercity`

- [ ] Backend endpoint contract'larını doğrula ve eşleştir:
  - `POST /auth/send-otp` → `{email}` → response: `{message, email_type, university_domain, dev_otp?}`
  - `POST /auth/verify-otp` → `{email, otp, username?, display_name?}` → response: `{user, access_token, refresh_token}`
  - `POST /auth/link-university` → `{uni_email}` → response: `{message, university_domain, dev_otp?}`
  - `POST /auth/verify-university-otp` → `{uni_email, otp}` (Bearer token required) → response: `{message, access_token, refresh_token}`
  - `POST /auth/refresh` → `{refresh_token}` → response: `{access_token, refresh_token}`
- [ ] Tüm response parsing'de `response.data['data']` vs `response.data` farkını netleştir (backend nested `data` wrapper kullanıyor mu?)
- [ ] Her method `ApiException` fırlatsın, generic `catch(e)` yerine `on DioException catch(e)` kullansın
- [ ] Dev mode desteği: `X-Dev-Mode: true` header'ı ile OTP'yi response'dan oku (debug build'lerde)

### 1.3 AuthManager — Token Lifecycle
**Dosya**: `univercity/lib/core/auth/auth_manager.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] `logout()` methodunda `deleteAll()` kullan, tek tek silme yerine
- [ ] `isLoggedIn()` check'inde token'ın expire olup olmadığını kontrol et (JWT decode)
- [ ] `saveUser()` ve `getCurrentUser()` JSON encode/decode'da hata yakalansın
- [ ] Token key'leri const olarak tanımla (magic string yok)

### 1.4 Welcome Screen — Session Gate
**Dosya**: `univercity/lib/features/auth/screens/welcome_screen.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] `checkSession()` sonucunu beklerken loading spinner göster
- [ ] Session varsa otomatik redirect (AuthController'daki `ever()` listener halledecek)
- [ ] Session check sırasında butonları disable et
- [ ] Server config dialog'u sadece debug build'de göster (`kDebugMode` check)

### 1.5 Email Auth Screen — Temiz Input
**Dosya**: `univercity/lib/features/auth/screens/email_auth_screen.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] Email validation'ı güçlendir: `.edu.tr` veya `@gmail.com` pattern regex ile
- [ ] Üniversite algılama badge'ini temiz animasyonla göster
- [ ] Loading state: OTP gönderirken buton disabled + spinner
- [ ] Error state: inline hata mesajı (kırmızı text, input altında)
- [ ] Route argument'larını type-safe yap: `Get.arguments as Map` yerine null-safe cast

### 1.6 OTP Screen — Login vs Register Ayrımı
**Dosya**: `univercity/lib/features/auth/screens/otp_screen.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] **KRITIK**: `mode` parametresi ekle: `enum OtpMode { login, register, universityLink }`
- [ ] `login` mode'da: username/display_name alanlarını GIZLE, sadece OTP iste
- [ ] `register` mode'da: username + display_name alanlarını göster
- [ ] `universityLink` mode'da: sadece OTP iste, açıklama metni farklı olsun
- [ ] Auto-submit: 6 hane girildiğinde (login mode) veya submit butonuyla (register mode) doğrula
- [ ] 60 saniye resend timer'ı `GetxController` worker olarak yönet (StatefulWidget timer yerine)
- [ ] OTP input: her kutucuk arası otomatik focus geçişi

### 1.7 University Link Screen — Escape Hatch
**Dosya**: `univercity/lib/features/auth/screens/university_link_screen.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] **KRITIK**: Geri butonu ekle (AppBar leading) veya "Daha Sonra" skip butonu
- [ ] Skip durumunda `authState = authenticated` yap, ana ekrana yönlendir
- [ ] `.edu.tr` email validasyonu client-side
- [ ] Loading/error state'leri ekle

---

## BÖLÜM 2: Çıkış Butonunu Düzelt

Şu an logout hem `AuthController.logout()` içinde hem `nav.dart` listener'ında navigation yapıyor — race condition riski var. `welcome_screen.dart`'ta `late final Worker` dispose hatası var.

### 2.1 Logout Flow — Tek Kaynak
**Dosyalar**: `auth_controller.dart`, `nav.dart`, `welcome_screen.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] `AuthController.logout()` sadece state temizlesin, navigation yapMASIN:
  ```dart
  Future<void> logout() async {
    try {
      await _authManager.logout();
    } catch (_) {}
    user.value = null;
    authState.value = AuthState.unauthenticated;
    // Navigation authState listener tarafından yapılacak
  }
  ```
- [ ] `nav.dart`'taki `ever(user)` listener'ını kaldır — navigation artık `AuthController.ever(authState)` ile merkezi
- [ ] `welcome_screen.dart`'taki `late final Worker _sessionWorker` sorununu düzelt:
  - `late` kaldır, `Worker?` nullable yap
  - `dispose()`'da null-check ile dispose et
- [ ] Logout sonrası GetX controller cache'ini temizle: `Get.deleteAll(force: true)` veya selective delete

### 2.2 Settings Logout Button — UX
**Dosya**: `univercity/lib/features/settings/screens/settings_screen.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] Logout butonunda loading state ekle (çift tıklama koruması)
- [ ] Confirmation dialog'u Türkçe ve tutarlı:
  - Başlık: "Çıkış Yap"
  - Mesaj: "Hesabınızdan çıkış yapılacak. Devam etmek istiyor musunuz?"
  - Butonlar: "Vazgeç" (neutral) / "Çıkış Yap" (kırmızı)
- [ ] "Cikis Yap" → "Çıkış Yap" typo düzelt (Türkçe karakter)

### 2.3 Hamburger Menu Logout
**Dosya**: `univercity/lib/shared/widgets/hamburger_menu.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] Aynı confirmation dialog'u burada da kullan (shared dialog widget)
- [ ] "Çıkış Yap" buton stilini Settings ile aynı yap
- [ ] Drawer'ı kapatıp sonra logout yap (animation conflict önle)

---

## BÖLÜM 3: Uygulamayı Tutarlı Hale Getir

66 UX inconsistency bulundu. Bunları öncelik sırasına göre düzeltiyoruz.

### 3.1 Route String Sabitleri — Hardcoded String Temizliği
**Dosyalar**: `api_client.dart`, tüm navigation yapan dosyalar
**Atanan**: `flutter-univercity-dev`

- [ ] `api_client.dart` satır 138: `'/welcome'` → `Routes.welcome` import et ve kullan
- [ ] Tüm dosyalarda hardcoded route string'lerini `Routes.xxx` sabitine çevir
- [ ] `Routes` ve `AppRoutes` class'ları birleştir (redundant iki class var)

### 3.2 Shared Widgets — Tekrar Eden UI Pattern'leri Ortaklaştır
**Dosya**: `univercity/lib/shared/widgets/`
**Atanan**: `flutter-univercity-dev`

- [ ] `AppBackButton` widget'ı oluştur — tüm ekranlarda tutarlı geri butonu (icon + behavior)
- [ ] `AppEmptyState` widget'ını mevcut olmayan 5+ ekrana uygula
- [ ] `AppLoadingIndicator` — merkezi loading widget (CircularProgressIndicator wrapper)
- [ ] `AppErrorWidget` — retry butonlu hata widget'ı
- [ ] `AppConfirmDialog` — logout ve diğer onay dialog'ları için shared widget
- [ ] `AppStatCard` — ActivityScreen'deki `_StatCard`'ı shared'a taşı

### 3.3 Renk ve Tema Tutarlılığı
**Dosyalar**: Tüm ekranlar
**Atanan**: `flutter-univercity-dev`, audit: `ux-consistency-auditor`

- [ ] Hardcoded renkleri `AppColors` token'larına çevir (story, gamification, blog dosyaları)
- [ ] Scaffold background rengini tüm ekranlarda aynı yap (`Theme.of(context).scaffoldBackgroundColor`)
- [ ] Form input fill/focus renkleri tutarlı: `inputFill` token + `primary` focus
- [ ] Bottom sheet border radius tüm ekranlarda aynı (16 veya 20 — bir standart seç)
- [ ] AppBar title style'ı tüm ekranlarda aynı (`titleLarge` veya `headlineSmall`)

### 3.4 Türkçe String Tutarlılığı
**Dosyalar**: Tüm UI dosyaları
**Atanan**: `flutter-univercity-dev`

- [ ] Tüm Türkçe string'lerde encoding sorunlarını düzelt:
  - "Duzenle" → "Düzenle"
  - "Cikis Yap" → "Çıkış Yap"
  - "Universite Emaili" → "Üniversite E-postası"
- [ ] Uzun vadede `l10n/` klasörü veya en azından `strings.dart` sabitleri oluştur

### 3.5 Error Handling Standardizasyonu
**Dosyalar**: Tüm controller'lar ve service'ler
**Atanan**: `flutter-univercity-dev`

- [ ] Tüm controller'larda aynı hata yakalama pattern'i:
  ```dart
  try { ... }
  on ApiException catch (e) { error.value = e.userMessage; }
  on DioException catch (e) { error.value = 'Bağlantı hatası'; }
  catch (e) { error.value = 'Beklenmeyen hata'; }
  finally { isLoading.value = false; }
  ```
- [ ] Silent failure olan yerleri tespit et ve en azından `debugPrint` ile logla
- [ ] `explore_controller.dart`'taki tags load hatasını düzelt

### 3.6 Loading / Error / Empty State Tutarlılığı
**Dosyalar**: Tüm data-driven ekranlar
**Atanan**: `flutter-univercity-dev`, audit: `ux-consistency-auditor`

- [ ] Her data ekranında 3 state handle edilsin: loading, error, empty
- [ ] Loading: `AppLoadingIndicator` (shared)
- [ ] Error: `AppErrorWidget` + retry butonu (shared)
- [ ] Empty: `AppEmptyState` + açıklayıcı mesaj (shared)
- [ ] Pull-to-refresh: tüm liste ekranlarında `RefreshIndicator`

### 3.7 Navigation Tutarlılığı
**Dosyalar**: `nav.dart`, tüm ekranlar
**Atanan**: `flutter-univercity-dev`

- [ ] `Navigator.pop` vs `Get.back()` karışımını düzelt — sadece `Get.back()` kullan
- [ ] Bottom nav: ana tab ekranlarında visible, detail ekranlarda hidden (zaten yapılmış, doğrula)
- [ ] Push vs Replace tutarlılığı: detail ekranları push, auth flow replace

### 3.8 Font & Asset Declarations
**Dosya**: `univercity/pubspec.yaml`
**Atanan**: `flutter-univercity-dev`

- [ ] **KRITIK**: `pubspec.yaml`'da font tanımları yok — `Metropolis` font'u tanımla
- [ ] Font dosyalarını Nallagram'dan kopyala: `C:\Projeler\Nallagram\assets\fonts\Metropolis\`
- [ ] `pubspec.yaml`'da assets klasörünü tanımla (images/, fonts/)
- [ ] Font referanslarını doğrula: `nav.dart` ve `home_screen.dart`'taki `fontFamily: 'Metropolis'`

---

## BÖLÜM 4: Backend Doğrulama & JSON Alignment

### 4.1 JSON Field Mapping Audit
**Atanan**: `backend-flutter-univercity`

- [ ] Backend Go struct `json:` tag'leri ile Dart `fromJson` key'lerini karşılaştır
- [ ] Bilinen uyumsuzluklar:
  - Chat: Go `content` vs Dart `text` → Dart'ı düzelt
  - Chat: Go `sender_username` vs Dart `sender_name` → Dart'ı düzelt
  - User: Backend `uni_email` vs Frontend mapping doğrula
- [ ] `UserModel.fromJson()` ile backend `/auth/verify-otp` response'unu tam eşle
- [ ] Tüm model `fromJson`'larda missing field → null fallback (crash önle)

### 4.2 Token Refresh Contract
**Atanan**: `backend-flutter-univercity`

- [ ] `api_client.dart` token refresh logic'ini backend `/auth/refresh` contract'ıyla eşle
- [ ] Refresh başarısızsa: token temizle + auth state'i `unauthenticated` yap
- [ ] Backend'in döndüğü error format'ını (`{error: "..."}`) frontend'in parse ettiğiyle eşle

---

## Execution Order (Önerilen Sıralama)

1. **1.1** AuthController state machine → tüm auth'un temeli
2. **2.1** Logout flow fix → en acil bug
3. **1.3** AuthManager token lifecycle
4. **1.2** AuthService backend alignment
5. **1.6** OTP screen login/register ayrımı
6. **1.7** University link escape hatch
7. **1.4 + 1.5** Welcome + Email auth screen polish
8. **2.2 + 2.3** Logout UI tutarlılığı
9. **3.8** Font & asset fix (kritik, UI kırık olabilir)
10. **3.2** Shared widgets oluştur
11. **3.1 + 3.3 + 3.4** Route/renk/string tutarlılığı
12. **3.5 + 3.6** Error handling + state tutarlılığı
13. **3.7** Navigation tutarlılığı
14. **4.1 + 4.2** Backend JSON alignment
15. **Final**: `ux-consistency-auditor` ile full audit

---

## Agent Assignments Summary

| Agent | Sorumluluk |
|-------|-----------|
| `flutter-univercity-dev` | Auth screens, controllers, shared widgets, UI tutarlılığı — asıl iş gücü |
| `backend-flutter-univercity` | JSON field alignment, API contract doğrulama, service layer |
| `ux-consistency-auditor` | Her batch sonrası audit, pattern doğrulama |
| `bug-hunter` | Auth flow'u test et, regression kontrolü |
| `univercity-lead-architect` | Orchestration, kararlar, önceliklendirme |

---
---

# Sprint 2: Real-Time, File Upload, Blog Backend & Gamification Entegrasyonu

**Tarih**: 2026-03-13
**Durum**: ✅ TAMAMLANDI (2026-03-14)
**Hedef**: Blog backend'ini tamamla, WebSocket ile gerçek zamanlı chat'i aktifleştir, MinIO file upload pipeline'ını kur, push notification altyapısını ekle, gamification puanlama sistemiyle entegre et.
**Sonuç**: 8 bölüm, 30+ alt görev tamamlandı. 31 yeni dosya, 81 modified. 146 test (0 failure). Blog full-stack, WebSocket chat, file upload pipeline, gamification puanlama, push notification altyapısı (stub) hazır.

> Detaylı rapor: `SPRINT_REPORT.md`

**Önkoşul**: Sprint 1 (Auth Rewrite, Logout Fix & App Consistency) tamamlanmış olmalı.

---

## BÖLÜM 1: Blog Backend & Full-Stack Entegrasyonu

Blog feature'ında UI hazır ama backend yok — veritabanı tablosu, Go handler ve Flutter service eksik. Bu bölüm blog'u tam çalışır hale getirir.

### 1.1 Blog Database Migration
**Dosya**: `backend/migrations/004_blog.sql`
**Atanan**: `backend-flutter-univercity`

- [ ] `blogs` tablosu oluştur:
  ```sql
  CREATE TABLE blogs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    author_id UUID NOT NULL REFERENCES users(id),
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    summary VARCHAR(500),
    cover_image_url TEXT,
    category VARCHAR(50) NOT NULL DEFAULT 'general',
    tags TEXT[] DEFAULT '{}',
    read_time_minutes INT DEFAULT 1,
    like_count INT DEFAULT 0,
    comment_count INT DEFAULT 0,
    save_count INT DEFAULT 0,
    is_published BOOLEAN DEFAULT true,
    university_id UUID REFERENCES universities(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
  );
  ```
- [ ] `blog_likes` tablosu: `(blog_id, user_id)` unique constraint
- [ ] `blog_saves` tablosu: `(blog_id, user_id)` unique constraint
- [ ] Index'ler: `blogs(author_id)`, `blogs(university_id, created_at DESC)`, `blogs(category)`
- [ ] Migration'ı `docker-compose.yml` volume'una ekle

### 1.2 Blog Backend Handler
**Dosya**: `backend/services/content/internal/handler/blog_handler.go`
**Atanan**: `backend-flutter-univercity`

- [ ] `POST /content/blogs` — Blog oluştur (title, content, summary, category, tags, cover_image_url)
- [ ] `GET /content/blogs` — Blog listesi (query params: category, university_id, author_id, limit, offset)
- [ ] `GET /content/blogs/:id` — Tek blog detayı (like/save durumu dahil)
- [ ] `PUT /content/blogs/:id` — Blog güncelle (sadece yazar)
- [ ] `DELETE /content/blogs/:id` — Blog sil (sadece yazar)
- [ ] `POST /content/blogs/:id/like` — Blog beğen/beğenmekten vazgeç (toggle)
- [ ] `POST /content/blogs/:id/save` — Blog kaydet/kaldır (toggle)
- [ ] `GET /content/blogs/featured` — Öne çıkan bloglar (en çok beğenilen, editör seçimi)
- [ ] Blog kategorileri: `software, design, career, science, travel, art, technology, general`
- [ ] `read_time_minutes` otomatik hesapla: `len(content) / 200` (kelime/dakika tahmini)
- [ ] Route'ları gateway'e ekle: `gateway/cmd/main.go`

### 1.3 Blog Flutter Service
**Dosya**: `univercity/lib/features/blog/services/blog_service.dart`
**Atanan**: `backend-flutter-univercity`

- [ ] `BlogService` oluştur (`ApiClient` dependency injection ile):
  ```dart
  Future<List<Blog>> getBlogs({String? category, int limit = 20, int offset = 0})
  Future<Blog> getBlogById(String id)
  Future<Blog> createBlog({required String title, required String content, String? summary, String? category, List<String>? tags})
  Future<Blog> updateBlog(String id, {String? title, String? content})
  Future<void> deleteBlog(String id)
  Future<void> toggleLike(String id)
  Future<void> toggleSave(String id)
  Future<List<Blog>> getFeaturedBlogs()
  ```
- [ ] `InitialBinding` veya `BlogBinding`'e register et
- [ ] BlogModel `fromJson` mapping'ini backend response ile eşle

### 1.4 Blog Controller — Real API Bağlantısı
**Dosya**: `univercity/lib/features/blog/controllers/blog_controller.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] Static `allData` listesini kaldır, `BlogService` üzerinden gerçek veri çek
- [ ] `RxList<Blog> blogs`, `Rx<Blog?> selectedBlog`, `RxBool isLoading`
- [ ] Kategori filtreleme: `RxString selectedCategory` ile API'ye query gönder
- [ ] Pagination: infinite scroll ile `offset` artır
- [ ] Blog oluşturma: `BlogEditor` → `BlogService.createBlog()`
- [ ] Blog beğenme: optimistic update pattern'i uygula
- [ ] Error handling: Sprint 1'deki standart pattern (`ApiException`, `DioException`, generic)

### 1.5 Blog Editor — Backend Bağlantısı
**Dosya**: `univercity/lib/features/blog/screens/blog_editor_screen.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] Editor'dan submit'te `BlogController.createBlog()` çağır
- [ ] Loading state: submit sırasında buton disabled + spinner
- [ ] Success: blog listesine dön, snackbar göster
- [ ] Error: inline hata mesajı
- [ ] Cover image URL input'u ekle (ileride file upload ile değiştirilecek)
- [ ] Tag input'u chip formatında (virgülle ayır)

---

## BÖLÜM 2: WebSocket Chat — Gerçek Zamanlı Mesajlaşma

Chat altyapısı (REST endpoints + WebSocket handler) backend'de mevcut. Frontend'de `ChatSocketService` var ama wire edilmemiş. Bu bölüm chat'i tam real-time yapar.

### 2.1 WebSocket Service — Frontend Bağlantısı
**Dosya**: `univercity/lib/features/chat/services/chat_socket_service.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] WebSocket bağlantısını kur: `ws://10.0.2.2:8004/ws?token={access_token}`
- [ ] Bağlantı lifecycle yönet:
  - `connect()` — auth token ile WebSocket aç
  - `disconnect()` — temiz kapatma
  - `reconnect()` — auto-reconnect with exponential backoff (1s, 2s, 4s, max 30s)
- [ ] Incoming message parse: `Map<String, dynamic>` → `ChatMessage` model
- [ ] Outgoing message serialize: `ChatMessage` → JSON string
- [ ] Connection state: `RxBool isConnected` — UI'da bağlantı durumu göster
- [ ] `AuthController.logout()` tetiklendiğinde WebSocket'i kapat
- [ ] App lifecycle: `WidgetsBindingObserver` ile arka plana geçince disconnect, öne gelince reconnect

### 2.2 Chat Controller — Real-Time Entegrasyonu
**Dosya**: `univercity/lib/features/chat/controllers/chat_controller.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] `ChatSocketService` inject et, `onInit()`'te connect yap
- [ ] Gelen mesajları `RxList<ChatMessage> messages`'a ekle (real-time)
- [ ] Mesaj gönderme: WebSocket üzerinden gönder, optimistic update ile listeye ekle
- [ ] Mesaj durumu takibi: `sent` → `delivered` → `read` status update'leri WebSocket'ten dinle
- [ ] Typing indicator: WebSocket'e `{"type": "typing", "conversation_id": "..."}` gönder
- [ ] Typing dinle: karşı taraf yazdığında `RxBool isTyping` göster
- [ ] Conversations listesini WebSocket mesajlarıyla güncelle (son mesaj, unread count)
- [ ] `onClose()`'da WebSocket disconnect

### 2.3 Chat UI — Real-Time İyileştirmeleri
**Dosyalar**: `chat_detail_screen.dart`, `chat_home_screen.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] `ChatDetailScreen`: Mesaj listesi real-time güncellensin (scroll to bottom on new message)
- [ ] Typing indicator widget: "yazıyor..." animasyonu
- [ ] Online/offline durum göstergesi (yeşil/gri dot)
- [ ] Mesaj gönderme input'unda enter ile gönder + shift+enter ile yeni satır
- [ ] Gönderilen mesajda durum ikonu: ✓ sent, ✓✓ delivered, ✓✓(mavi) read
- [ ] `ChatHomeScreen`: Son mesaj ve unread count real-time güncellensin
- [ ] Bağlantı koptuğunda üstte "Bağlanıyor..." banner'ı göster

### 2.4 Chat Backend — WebSocket İyileştirmeleri
**Dosya**: `backend/services/chat/internal/handler/chat_handler.go`
**Atanan**: `backend-flutter-univercity`

- [ ] Typing event desteği ekle: `{"type": "typing", "conversation_id": "..."}`
- [ ] Read receipt event: mesaj okunduğunda karşı tarafa bildir
- [ ] Online/offline tracking: WebSocket bağlantısına göre durum tut (Redis'te)
- [ ] Message delivery confirmation: mesaj kaydedildiğinde `{"type": "delivered", "message_id": "..."}` gönder
- [ ] Connection heartbeat: 30 saniyede bir ping/pong ile bağlantı canlılığı kontrol et

---

## BÖLÜM 3: MinIO File Upload Pipeline

MinIO (S3-compatible) Docker'da çalışıyor ama hiçbir feature file upload kullanmıyor. Avatar, post media, story, blog cover image hepsi URL input'u ile çalışıyor. Bu bölüm gerçek file upload pipeline'ını kurar.

### 3.1 Upload Backend Service
**Dosya**: `backend/services/content/internal/handler/upload_handler.go`
**Atanan**: `backend-flutter-univercity`

- [ ] MinIO client setup: `minio-go` SDK ile bağlantı kur
  - Endpoint: `minio:9000` (Docker network içinde)
  - Credentials: `univercity` / `univercity123`
- [ ] Bucket'lar oluştur (otomatik init): `avatars`, `posts`, `stories`, `blogs`
- [ ] `POST /content/upload` endpoint'i:
  - Multipart form-data kabul et
  - Dosya boyutu limiti: avatar 5MB, post media 50MB, story 100MB
  - Kabul edilen formatlar: JPEG, PNG, WebP, MP4, MOV
  - Dosya adı: `{bucket}/{user_id}/{uuid}.{ext}`
  - Response: `{"url": "http://localhost:9000/avatars/user-id/uuid.jpg"}`
- [ ] `DELETE /content/upload/:key` — Dosya sil (yetkilendirme kontrolü)
- [ ] Thumbnail oluşturma: büyük image'ları 300x300 thumbnail olarak kaydet (opsiyonel)
- [ ] Pre-signed URL desteği: frontend direkt MinIO'ya upload edebilsin (opsiyonel, performans için)
- [ ] Gateway route'u: `/content/upload` → content-service

### 3.2 Upload Flutter Service
**Dosya**: `univercity/lib/core/api/upload_service.dart`
**Atanan**: `backend-flutter-univercity`

- [ ] `UploadService` oluştur:
  ```dart
  Future<String> uploadFile(File file, {required String bucket, void Function(double)? onProgress})
  Future<void> deleteFile(String url)
  ```
- [ ] `Dio` ile multipart upload, progress callback ile
- [ ] `image_picker` veya `file_picker` paketini `pubspec.yaml`'a ekle
- [ ] Dosya boyutu kontrolü client-side (limit aşılırsa hata göster)
- [ ] Format kontrolü client-side (kabul edilen uzantılar)
- [ ] `InitialBinding`'e register et

### 3.3 Avatar Upload Entegrasyonu
**Dosyalar**: `edit_profile_screen.dart`, `profile_controller.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] Profil düzenleme ekranına kamera/galeri seçici ekle
- [ ] Fotoğraf seç → `UploadService.uploadFile(file, bucket: 'avatars')` → URL al
- [ ] URL'yi `UserService.updateProfile(avatarUrl: url)` ile backend'e gönder
- [ ] Upload sırasında progress indicator göster (yüzde veya circular)
- [ ] Hata durumunda: "Fotoğraf yüklenemedi, tekrar deneyin" mesajı

### 3.4 Post Media Upload Entegrasyonu
**Dosyalar**: `create_screen.dart`, `create_controller.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] URL input'unu kaldır, kamera/galeri seçici ile değiştir
- [ ] Çoklu medya seçimi destekle (max 5 dosya)
- [ ] Her dosya için ayrı upload progress göster
- [ ] Tüm dosyalar yüklendikten sonra post oluştur (URL'leri `media_urls` array'ine koy)
- [ ] Upload iptal desteği: kullanıcı geri giderse upload'u cancel et

### 3.5 Story Media Upload Entegrasyonu
**Dosyalar**: `create_story_screen.dart`, `story_controller.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] Story oluşturmada kamera/galeri ile medya seç
- [ ] Upload → URL al → `StoryService.createStory(mediaUrl: url)` çağır
- [ ] Video story desteği: video seçimi ve upload'u
- [ ] Upload progress: tam ekran overlay ile göster

---

## BÖLÜM 4: Push Notification Altyapısı (FCM)

Uygulama şu an sadece polling ile bildirim alıyor. Gerçek push notification için Firebase Cloud Messaging (FCM) entegrasyonu gerekli.

### 4.1 Flutter FCM Setup
**Dosyalar**: `pubspec.yaml`, `main.dart`, yeni: `core/notifications/notification_service.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] `firebase_messaging` ve `firebase_core` paketlerini ekle
- [ ] `NotificationService` oluştur:
  - `initialize()` — FCM token al, backend'e kaydet
  - `onMessage()` — foreground notification handling
  - `onBackgroundMessage()` — background notification handling
  - `onTokenRefresh()` — token değiştiğinde backend'e güncelle
- [ ] Local notification display: `flutter_local_notifications` ile foreground'da bildirim göster
- [ ] Notification tap handling: bildirim tipine göre doğru ekrana yönlendir
  - `like` → ilgili post'a git
  - `comment` → ilgili post'un comment ekranına git
  - `follow` → kullanıcı profiline git
  - `message` → chat detay ekranına git
  - `event_invite` → event detay ekranına git
- [ ] `InitialBinding`'de initialize et, `AuthController` logout'ta token'ı backend'den sil

### 4.2 Backend FCM Token Management
**Dosya**: `backend/services/user/internal/handler/user_handler.go`
**Atanan**: `backend-flutter-univercity`

- [ ] `fcm_tokens` tablosu oluştur (migration):
  ```sql
  CREATE TABLE fcm_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    token TEXT NOT NULL UNIQUE,
    device_type VARCHAR(20) DEFAULT 'android',
    created_at TIMESTAMPTZ DEFAULT NOW()
  );
  ```
- [ ] `POST /user/fcm-token` — FCM token kaydet/güncelle
- [ ] `DELETE /user/fcm-token` — Logout'ta token sil
- [ ] FCM token'ı user context'ine bağla (multi-device desteği)

### 4.3 Backend Push Notification Sender
**Dosya**: `backend/pkg/notification/fcm.go`
**Atanan**: `backend-flutter-univercity`

- [ ] Firebase Admin SDK (`firebase.google.com/go/v4/messaging`) entegre et
- [ ] `SendPushNotification(userId, title, body, data)` fonksiyonu
- [ ] Bildirim gönderme tetikleyicileri:
  - Post beğenildiğinde → post sahibine push
  - Yorum yapıldığında → post sahibine push
  - Takip edildiğinde → takip edilen kişiye push
  - Mesaj geldiğinde → alıcıya push (WebSocket bağlı değilse)
  - Etkinlik daveti → davet edilen kişiye push
- [ ] Rate limiting: aynı kullanıcıya dakikada max 5 push
- [ ] Batch notification: "10 kişi gönderini beğendi" şeklinde gruplama

---

## BÖLÜM 5: Gamification Entegrasyonu & Puan Sistemi

Gamification backend'de ve frontend'de mevcut ama tam entegre değil. Puanlar gerçek aksiyonlarla kazanılmıyor, leaderboard gerçek veriye bağlı değil.

### 5.1 Backend Puan Kazanma Tetikleyicileri
**Dosya**: `backend/services/content/internal/handler/` (ilgili handler'lar)
**Atanan**: `backend-flutter-univercity`

- [ ] Puan kazanma kuralları (her aksiyon sonrası `user_points` tablosunu güncelle):
  | Aksiyon | Puan | Günlük Limit |
  |---------|------|--------------|
  | Post oluştur | +10 | 50 |
  | Yorum yaz | +5 | 25 |
  | Beğeni al | +2 | 20 |
  | Story paylaş | +5 | 15 |
  | Blog yaz | +20 | 40 |
  | Takipçi kazan | +3 | 15 |
  | Etkinliğe katıl | +10 | 30 |
  | Kulübe katıl | +15 | 15 |
  | Günlük giriş | +5 | 5 |
- [ ] `addPoints(userId, points, reason)` helper fonksiyon oluştur
- [ ] Streak hesaplama: `streak_days` alanını günlük giriş ile artır, kayıp günde sıfırla
- [ ] Level otomatik güncelleme: puan değiştiğinde level threshold kontrol et
- [ ] Badge unlock kontrolü: puan/aksiyon sonrası badge kazanma koşullarını kontrol et

### 5.2 Badge Unlock Sistemi
**Dosya**: `backend/services/user/internal/handler/gamification_handler.go`  (yeni veya mevcut)
**Atanan**: `backend-flutter-univercity`

- [ ] Badge unlock koşulları:
  | Badge | Koşul |
  |-------|-------|
  | İlk Adım | İlk post paylaş |
  | Sosyal Kelebek | 10 farklı kişiyi takip et |
  | İçerik Üreticisi | 50 post paylaş |
  | Yorum Kralı | 100 yorum yaz |
  | Hafta Savaşçısı | 7 gün üst üste giriş yap |
  | Ay Yıldızı | 30 gün üst üste giriş yap |
  | Üniversite Elçisi | Üniversite email'ini doğrula |
  | Kulüp Kurucusu | Bir kulüp oluştur |
  | Etkinlik Organizatörü | Bir etkinlik oluştur |
  | Blog Yazarı | İlk blog yazısını yayınla |
- [ ] Badge kazanıldığında `user_badges` tablosuna kayıt ekle
- [ ] Badge kazanıldığında notification oluştur (Activity feed'e düşsün)
- [ ] Badge kazanıldığında push notification gönder

### 5.3 Frontend Puan Gösterimi
**Dosyalar**: `gamification_controller.dart`, `profile_screen.dart`, `nav.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] `GamificationController`'ı gerçek API'ye bağla (`GET /user/gamification/points`)
- [ ] Her puan kazanma aksiyonundan sonra XP animasyonu göster (küçük "+10 XP" toast)
- [ ] Profil ekranında level badge'i ve progress bar göster
- [ ] Level up olduğunda kutlama animasyonu (confetti veya özel dialog)
- [ ] Badge kazanıldığında unlock animasyonu (badge detay popup)
- [ ] Nav bar'da veya profil'de streak sayacı göster (🔥 7 gün)

### 5.4 Leaderboard — Gerçek Veri
**Dosyalar**: `leaderboard_screen.dart`, `gamification_controller.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] Leaderboard'u gerçek API'ye bağla (`GET /user/gamification/leaderboard`)
- [ ] Filtreleme: "Üniversitem" vs "Tüm Üniversiteler" toggle
- [ ] Haftalık / Aylık / Tüm zamanlar tab'ları
- [ ] Kullanıcının kendi sıralamasını göster (listenin neresinde olduğu)
- [ ] Pull-to-refresh ile güncelle
- [ ] Top 3 için özel tasarım (altın/gümüş/bronz)

---

## BÖLÜM 6: Feed & Explore İyileştirmeleri

### 6.1 Feed Performans & Caching
**Dosyalar**: `feed_controller.dart`, `post_service.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] Hive ile feed cache: ilk açılışta cache'den göster, arka planda API'den güncelle
- [ ] Feed'de post silme desteği (kendi postlarını sil)
- [ ] Post kaydetme/bookmark toggle'ı: `PostService.toggleSave()` → optimistic update
- [ ] Post raporlama: "Bildir" butonu → basit form (spam, uygunsuz içerik, diğer)
- [ ] Saved posts ekranı: kaydedilen postları listele (profil altında veya ayrı ekran)

### 6.2 Post Detail Screen — Zenginleştirme
**Dosya**: `univercity/lib/features/feed/screens/post_detail_screen.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] Post detail ekranını tam implement et (şu an ~26 satır placeholder):
  - Post içeriği tam görünüm
  - Medya (resim/video) tam ekran görünüm
  - Beğeni/yorum/kaydetme butonları
  - Yorum listesi (inline, altta)
  - Yazar bilgisi + takip butonu
  - Konum bilgisi (varsa harita mini view)
  - Paylaş butonu
- [ ] Deep link desteği: post URL'si ile direkt açılabilsin

### 6.3 Explore — Gelişmiş Arama
**Dosya**: `univercity/lib/features/explore/screens/explore_screen.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] Arama geçmişi: son 10 aramayı Hive'da sakla, arama boşken göster
- [ ] Arama önerileri: yazarken debounce ile API'den suggestion al
- [ ] Filtre seçenekleri: post tipi (tweet/photo/video/blog), tarih aralığı, üniversite
- [ ] Trending hashtag'lere tıklayınca o tag ile arama yap
- [ ] Kullanıcı aramada profil kartı göster (avatar + bio snippet)

---

## BÖLÜM 7: Settings & Profil Tamamlama

### 7.1 Settings Backend Sync
**Dosyalar**: `settings_screen.dart`, backend: `user_handler.go`
**Atanan**: `backend-flutter-univercity`

- [ ] `user_settings` tablosu oluştur (migration):
  ```sql
  CREATE TABLE user_settings (
    user_id UUID PRIMARY KEY REFERENCES users(id),
    theme VARCHAR(10) DEFAULT 'system',
    language VARCHAR(5) DEFAULT 'tr',
    notification_likes BOOLEAN DEFAULT true,
    notification_comments BOOLEAN DEFAULT true,
    notification_follows BOOLEAN DEFAULT true,
    notification_messages BOOLEAN DEFAULT true,
    notification_events BOOLEAN DEFAULT true,
    is_private BOOLEAN DEFAULT false,
    updated_at TIMESTAMPTZ DEFAULT NOW()
  );
  ```
- [ ] `GET /user/settings` — Kullanıcı ayarlarını getir
- [ ] `PUT /user/settings` — Ayarları güncelle
- [ ] Frontend: ayar değiştiğinde backend'e sync et
- [ ] Frontend: login sonrası ayarları backend'den çek ve uygula

### 7.2 Profil Tamamlama
**Dosyalar**: `profile_screen.dart`, `user_profile_screen.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] Profil'de kullanıcının blog yazılarını tab olarak göster (Posts / Blogs)
- [ ] Profil'de kazanılan badge'leri grid olarak göster
- [ ] Profil'de kulüp üyeliklerini göster
- [ ] Takipçi/takip edilen listesi: tıklanınca kullanıcı listesi ekranı aç
- [ ] Engelleme fonksiyonu: "Engelle" butonu profil menüsüne ekle (backend desteği ile)

### 7.3 Bildirim Tercihleri
**Dosya**: `univercity/lib/features/settings/screens/settings_screen.dart`
**Atanan**: `flutter-univercity-dev`

- [ ] Settings'e "Bildirimler" bölümü ekle:
  - Beğeniler: açık/kapalı switch
  - Yorumlar: açık/kapalı switch
  - Takip: açık/kapalı switch
  - Mesajlar: açık/kapalı switch
  - Etkinlikler: açık/kapalı switch
- [ ] Switch değiştiğinde `PUT /user/settings` ile backend'e sync et
- [ ] Backend: push notification göndermeden önce kullanıcı tercihlerini kontrol et

---

## BÖLÜM 8: Test & Kalite

### 8.1 Backend Unit Tests
**Dosyalar**: `backend/services/*/internal/handler/*_test.go`
**Atanan**: `backend-flutter-univercity`

- [ ] Auth handler testleri: OTP gönderme, doğrulama, token refresh
- [ ] Blog handler testleri: CRUD operasyonları
- [ ] Upload handler testleri: dosya boyutu/format kontrolü
- [ ] Chat handler testleri: mesaj gönderme, conversation oluşturma
- [ ] Gamification testleri: puan hesaplama, badge unlock
- [ ] Test coverage hedefi: %70+

### 8.2 Flutter Widget Tests
**Dosya**: `univercity/test/`
**Atanan**: `flutter-univercity-dev`

- [ ] Auth flow widget testleri: login → OTP → success akışı
- [ ] Blog editor testi: form validasyonu, submit
- [ ] Chat message testi: mesaj gönderme, liste güncellenmesi
- [ ] Shared widget testleri: `AppConfirmDialog`, `AppLoadingIndicator`, `AppErrorWidget`
- [ ] Test coverage hedefi: %60+

### 8.3 Integration Testing
**Atanan**: `bug-hunter`

- [ ] Auth flow end-to-end: kayıt → login → profil görüntüleme
- [ ] Blog flow: oluştur → listele → detay → beğen
- [ ] Chat flow: conversation oluştur → mesaj gönder → real-time al
- [ ] File upload flow: fotoğraf seç → upload → URL doğrula
- [ ] Gamification flow: post oluştur → puan kazan → leaderboard kontrol

---

## Execution Order (Önerilen Sıralama)

1. **1.1** Blog database migration → foundation
2. **1.2** Blog backend handler → API ready
3. **1.3 + 1.4** Blog service + controller → full-stack blog
4. **1.5** Blog editor backend bağlantısı
5. **3.1** Upload backend service → MinIO pipeline
6. **3.2** Upload Flutter service → client-side upload
7. **3.3** Avatar upload entegrasyonu → en görünür feature
8. **3.4 + 3.5** Post + Story media upload
9. **2.1** WebSocket service → chat foundation
10. **2.2 + 2.3** Chat controller + UI → real-time chat
11. **2.4** Chat backend WebSocket iyileştirmeleri
12. **5.1 + 5.2** Gamification backend tetikleyiciler + badge unlock
13. **5.3 + 5.4** Gamification frontend + leaderboard
14. **4.1 + 4.2 + 4.3** Push notification altyapısı (FCM)
15. **6.1 + 6.2 + 6.3** Feed & Explore iyileştirmeleri
16. **7.1 + 7.2 + 7.3** Settings sync + profil tamamlama
17. **8.1 + 8.2** Backend + Frontend testleri
18. **8.3** Integration testing — `bug-hunter` ile full audit

---

## Agent Assignments Summary — Sprint 2

| Agent | Sorumluluk |
|-------|-----------|
| `flutter-univercity-dev` | Blog controller/editor, WebSocket chat, file upload UI, gamification frontend, feed/explore iyileştirmeleri, settings UI, widget testleri |
| `backend-flutter-univercity` | Blog backend (migration, handler, service), upload pipeline (MinIO), FCM token management, push notification sender, gamification tetikleyiciler, settings sync, blog/upload Flutter service, backend testleri |
| `ux-consistency-auditor` | Her batch sonrası UI tutarlılık kontrolü, yeni ekranların mevcut pattern'lerle uyumu |
| `bug-hunter` | Integration testing, regression kontrolü, WebSocket edge case'leri, upload hata senaryoları |
| `gamification-ux-advisor` | Puan gösterimi UX, badge unlock animasyonu, leaderboard tasarımı, streak mekanikleri |
| `ui-designer` | Blog editor UI, file upload progress UI, chat real-time UI, notification center tasarımı |
| `univercity-lead-architect` | Sprint koordinasyonu, önceliklendirme, cross-feature bağımlılık yönetimi |

---

## Sprint 2 Başarı Kriterleri

- [ ] Blog: Oluşturma → listeleme → detay → beğenme akışı çalışıyor
- [ ] Chat: Gerçek zamanlı mesaj gönderme/alma WebSocket üzerinden çalışıyor
- [ ] File Upload: Profil fotoğrafı ve post media'sı MinIO'ya yüklenip gösterilebiliyor
- [ ] Gamification: Aksiyonlar puan kazandırıyor, badge'ler unlock oluyor, leaderboard gerçek veri gösteriyor
- [ ] Push Notification: FCM token kaydedilip, beğeni/yorum/mesaj bildirimi geliyor
- [ ] Settings: Tema/dil/bildirim tercihleri backend'e sync ediliyor
- [ ] Test Coverage: Backend %70+, Frontend %60+
