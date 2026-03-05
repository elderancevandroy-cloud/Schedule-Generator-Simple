# Schedule Generator AI - Dokumentasi Lengkap

Aplikasi Schedule Generator AI berbasis Flutter dengan integrasi AI untuk generate jadwal harian otomatis. Dokumentasi ini menjelaskan langkah demi langkah cara membuat dan menjalankan project ini.

## 📋 Daftar Isi

1. [Persiapan](#persiapan)
2. [Struktur Project](#struktur-project)
3. [Langkah 1: Inisialisasi Project](#langkah-1-inisialisasi-project)
4. [Langkah 2: Konfigurasi Dependencies](#langkah-2-konfigurasi-dependencies)
5. [Langkah 3: Generate Model Files](#langkah-3-generate-model-files)
6. [Langkah 4: Konfigurasi Web](#langkah-4-konfigurasi-web)
7. [Langkah 5: Running Aplikasi](#langkah-5-running-aplikasi)
8. [Fitur Aplikasi](#fitur-aplikasi)
9. [Penjelasan Arsitektur](#penjelasan-arsitektur)
10. [Troubleshooting](#troubleshooting)

---

## Persiapan

### Prerequisites

Pastikan Anda sudah menginstall:
- **Flutter SDK** (versi 3.0.0 atau lebih baru)
- **Dart SDK** (sudah include dengan Flutter)
- **Android Studio** atau **VS Code** dengan Flutter extension
- **Chrome Browser** untuk testing di web
- **Git** untuk version control

### Cek Flutter Installation

```bash
flutter doctor
```

Pastikan semua checkmarks hijau (✓).

---

## Struktur Project

```
schedule_generator_app/
├── android/                          # Android-specific code
├── ios/                              # iOS-specific code
├── web/                              # Web configuration
│   ├── index.html
│   ├── manifest.json
│   └── icons/
├── lib/                              # Main Dart code
│   ├── constants/                    # App constants
│   │   ├── app_constants.dart
│   │   └── constants.dart
│   ├── models/                       # Data models
│   │   ├── task_model.dart
│   │   ├── task_model.g.dart        # Generated
│   │   ├── schedule_model.dart
│   │   ├── schedule_model.g.dart    # Generated
│   │   ├── category_model.dart
│   │   ├── ai_prompt_model.dart
│   │   └── models.dart
│   ├── providers/                    # State management
│   │   ├── schedule_provider.dart
│   │   └── providers.dart
│   ├── screens/                      # UI screens
│   │   ├── home/
│   │   │   └── home_screen.dart
│   │   ├── generate/
│   │   │   └── generate_screen.dart
│   │   ├── detail/
│   │   │   └── detail_screen.dart
│   │   ├── history/
│   │   │   └── history_screen.dart
│   │   └── screens.dart
│   ├── services/                     # Business logic
│   │   ├── ai_service.dart
│   │   ├── schedule_service.dart
│   │   └── services.dart
│   ├── utils/                        # Utilities
│   │   ├── logger.dart
│   │   └── utils.dart
│   ├── widgets/                      # Reusable widgets
│   │   ├── schedule_card.dart
│   │   ├── custom_text_field.dart
│   │   ├── empty_state_widget.dart
│   │   └── widgets.dart
│   └── main.dart                     # Entry point
├── assets/
│   ├── json/                         # Mock data
│   └── images/                       # Images
├── test/                             # Unit & widget tests
├── pubspec.yaml                      # Dependencies
├── analysis_options.yaml             # Lint rules
├── README.md                         # This file
├── WEB_SETUP.md                      # Web setup guide
├── QUICK_START.md                    # Quick start guide
├── DEPLOYMENT_SUMMARY.md             # Deployment summary
└── FIXES_APPLIED.md                  # Applied fixes
```

---

## Langkah 1: Inisialisasi Project

### 1.1 Buat Project Baru

Buka terminal dan jalankan:

```bash
# Navigate ke folder tempat Anda ingin membuat project
cd /path/to/your/projects

# Buat project Flutter baru
flutter create schedule_generator_app

# Masuk ke folder project
cd schedule_generator_app
```

### 1.2 Buka Project di IDE

```bash
# VS Code
code .

# Android Studio
studio .
```

### 1.3 Test Project Default

```bash
# Jalankan di emulator/device yang tersedia
flutter run
```

Jika berhasil, Anda akan melihat aplikasi counter default Flutter.

---

## Langkah 2: Konfigurasi Dependencies

### 2.1 Edit pubspec.yaml

Buka file `pubspec.yaml` dan ganti bagian dependencies dengan:

```yaml
name: schedule_generator_app
description: A Flutter Schedule Generator App with AI Integration
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.6
  
  # State Management
  provider: ^6.1.1
  flutter_bloc: ^8.1.3
  
  # AI & API Integration
  http: ^1.1.0
  dio: ^5.4.0
  
  # Local Storage (Web Compatible)
  shared_preferences: ^2.2.2
  
  # UI Components
  flutter_slidable: ^3.0.1
  fluttertoast: ^8.2.4
  shimmer: ^3.0.0
  flutter_spinkit: ^5.2.0
  table_calendar: ^3.0.9
  intl: ^0.18.1
  
  # Utils
  uuid: ^4.2.2
  json_annotation: ^4.8.1
  freezed_annotation: ^2.4.1
  equatable: ^2.0.5
  logger: ^2.0.2+1
  
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.1
  build_runner: ^2.4.8
  json_serializable: ^6.7.1
  freezed: ^2.4.6
  mockito: ^5.4.4
  bloc_test: ^9.1.5

flutter:
  uses-material-design: true
  
  assets:
    - assets/json/
    - assets/images/
```

### 2.2 Install Dependencies

```bash
flutter pub get
```

### 2.3 Penjelasan Packages

| Package | Fungsi |
|---------|--------|
| `provider` | State management sederhana dan efisien |
| `http` & `dio` | HTTP requests untuk AI API |
| `shared_preferences` | Local storage (web compatible) |
| `flutter_slidable` | Swipeable list items |
| `intl` | Format tanggal dan waktu |
| `uuid` | Generate unique IDs |
| `json_annotation` | JSON serialization |
| `build_runner` | Code generation |

---

## Langkah 3: Generate Model Files

### 3.1 Buat Folder Struktur

```bash
# Buat folder struktur
mkdir -p lib/constants
mkdir -p lib/models
mkdir -p lib/providers
mkdir -p lib/screens/home
mkdir -p lib/screens/generate
mkdir -p lib/screens/detail
mkdir -p lib/screens/history
mkdir -p lib/services
mkdir -p lib/utils
mkdir -p lib/widgets
mkdir -p assets/json
mkdir -p assets/images
```

### 3.2 Generate File .g.dart

Setelah membuat semua model files (task_model.dart, schedule_model.dart, dll), jalankan:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Perintah ini akan generate file:
- `lib/models/task_model.g.dart`
- `lib/models/schedule_model.g.dart`
- `lib/models/category_model.g.dart`
- `lib/models/ai_prompt_model.g.dart`

### 3.3 Watch Mode (Optional)

Untuk auto-generate saat development:

```bash
flutter pub run build_runner watch
```

---

## Langkah 4: Konfigurasi Web

### 4.1 Buat Konfigurasi Web

```bash
flutter create . --platforms=web
```

Perintah ini akan membuat:
- Folder `web/`
- File `web/index.html`
- File `web/manifest.json`
- Icons untuk web

### 4.2 Verifikasi Web Support

```bash
flutter devices
```

Pastikan Chrome muncul di list devices.

---

## Langkah 5: Running Aplikasi

### 5.1 Jalankan di Web (Development)

```bash
flutter run -d chrome --web-port=8080
```

Aplikasi akan terbuka di: **http://localhost:8080**

### 5.2 Jalankan di Android

```bash
# Pastikan emulator/device sudah running
flutter devices

# Jalankan aplikasi
flutter run -d <device_id>
```

### 5.3 Jalankan di iOS (Mac only)

```bash
flutter run -d <ios_device_id>
```

### 5.4 Build untuk Production

```bash
# Build Web
flutter build web --release

# Build Android APK
flutter build apk --release

# Build Android App Bundle
flutter build appbundle --release

# Build iOS (Mac only)
flutter build ios --release
```

---

## Fitur Aplikasi

### ✨ Fitur Utama

| Fitur | Deskripsi |
|-------|-----------|
| **AI Schedule Generation** | Generate jadwal otomatis dengan AI (Mock/OpenAI) |
| **Task Management** | Tambah, edit, hapus, dan tandai task selesai |
| **Progress Tracking** | Pantau completion rate dan statistik |
| **Active Schedule** | Set schedule aktif untuk fokus |
| **History & Search** | Lihat dan cari riwayat schedules |
| **Local Storage** | Data tersimpan di browser localStorage |
| **Responsive UI** | UI responsive untuk berbagai ukuran layar |
| **Multiple Categories** | Work, Study, Personal, Fitness, Meeting, Break |

### 🎯 Kategori Schedule

| Kategori | Warna | Icon | Deskripsi |
|----------|-------|------|-----------|
| Work | Blue | 💼 | Pekerjaan dan tugas profesional |
| Study | Purple | 📚 | Belajar dan aktivitas edukasi |
| Personal | Red | 🧘 | Pengembangan diri dan self-care |
| Fitness | Green | 💪 | Olahraga dan aktivitas fisik |
| Meeting | Orange | 🤝 | Meeting dan appointment |
| Break | Teal | ☕ | Istirahat dan waktu luang |

### 📊 Priority Levels

- **High** (Merah) - Prioritas tinggi, urgent
- **Medium** (Orange) - Prioritas sedang
- **Low** (Hijau) - Prioritas rendah

---

## Penjelasan Arsitektur

### Layer Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         UI Layer                            │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │ HomeScreen  │  │GenerateScreen│  │   DetailScreen      │  │
│  └─────────────┘  └─────────────┘  └─────────────────────┘  │
│  ┌─────────────┐  ┌────────────────────────────────────────┐ │
│  │HistoryScreen│  │           Custom Widgets               │ │
│  └─────────────┘  └────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    State Management Layer                   │
│              ┌─────────────────────────┐                    │
│              │    ScheduleProvider     │                    │
│              │  (ChangeNotifier)       │                    │
│              └─────────────────────────┘                    │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                     Service Layer                           │
│  ┌──────────────────┐        ┌──────────────────────────┐   │
│  │  ScheduleService │        │       AiService          │   │
│  │  (Local Storage) │        │  (OpenAI / Mock AI)      │   │
│  └──────────────────┘        └──────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      Data Layer                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐   │
│  │ScheduleModel │  │  TaskModel   │  │  CategoryModel   │   │
│  └──────────────┘  └──────────────┘  └──────────────────┘   │
│  ┌──────────────────────────────────────────────────────┐    │
│  │      SharedPreferences (localStorage)                │    │
│  └──────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
```

### Data Flow

1. **User** membuka aplikasi → `main.dart` → `HomeScreen`
2. **Load data** → `ScheduleProvider.loadSchedules()` → `ScheduleService`
3. **Generate schedule** → `GenerateScreen` → `AiService.generateSchedule()`
4. **Simpan schedule** → `ScheduleProvider.saveSchedule()` → `SharedPreferences`
5. **View detail** → `DetailScreen` → Tampilkan tasks
6. **Update task** → `ScheduleProvider.toggleTaskComplete()` → Update UI

### State Management dengan Provider

```dart
// Di main.dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(
      create: (_) => ScheduleProvider(
        scheduleService: scheduleService,
        aiService: aiService,
      ),
    ),
  ],
  child: MaterialApp(...),
)

// Di widget
Consumer<ScheduleProvider>(
  builder: (context, provider, child) {
    return ListView.builder(
      itemCount: provider.schedules.length,
      itemBuilder: (context, index) {
        return ScheduleCard(schedule: provider.schedules[index]);
      },
    );
  },
)
```

---

## Troubleshooting

### Issue: Port 8080 sudah digunakan

**Error:**
```
Failed to bind web development server: SocketException
```

**Solusi:**
```bash
# Gunakan port lain
flutter run -d chrome --web-port=8081
```

### Issue: File .g.dart tidak ditemukan

**Error:**
```
lib/models/task_model.g.dart not found
```

**Solusi:**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: Build error setelah update dependencies

**Solusi:**
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

### Issue: Hot reload tidak bekerja

**Solusi:**
- Tekan `r` di terminal untuk hot reload
- Tekan `R` untuk hot restart
- Atau restart aplikasi: `q` lalu `flutter run`

### Issue: Browser tidak terbuka otomatis

**Solusi:**
Buka manual di browser: `http://localhost:8080`

### Issue: Camera permission (untuk mobile)

**Android:** Tambahkan di `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.INTERNET" />
```

**iOS:** Tambahkan di `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>We need camera access to scan QR codes</string>
```

### Issue: Overflow warning di console

**Warning:**
```
A RenderFlex overflowed by 18 pixels
```

**Solusi:**
Sudah diperbaiki dengan menambahkan `SingleChildScrollView` di `EmptyStateWidget`.

---

## Keyboard Shortcuts (Development)

Saat aplikasi berjalan di terminal:

| Key | Action |
|-----|--------|
| `r` | Hot reload (reload cepat) |
| `R` | Hot restart (restart penuh) |
| `h` | Help (lihat semua commands) |
| `d` | Detach (lepas dari terminal tapi app tetap jalan) |
| `c` | Clear screen |
| `q` | Quit (tutup aplikasi) |

---

## Testing

### Unit Tests

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/unit/schedule_service_test.dart

# Run with coverage
flutter test --coverage
```

### Widget Tests

```bash
flutter test test/widget/home_screen_test.dart
```

### Integration Tests

```bash
flutter test integration_test/app_test.dart
```

---

## Deployment

### Deploy ke Firebase Hosting

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Initialize
firebase init hosting

# Build
flutter build web --release

# Deploy
firebase deploy
```

### Deploy ke Netlify

1. Build aplikasi:
```bash
flutter build web --release
```

2. Drag & drop folder `build/web/` ke Netlify dashboard

### Deploy ke Vercel

```bash
# Install Vercel CLI
npm install -g vercel

# Deploy
vercel --prod
```

### Deploy ke GitHub Pages

```bash
# Build dengan base href
flutter build web --base-href "/repository-name/"

# Push ke gh-pages branch
git subtree push --prefix build/web origin gh-pages
```

---

## Konfigurasi AI Service

### Mode 1: Mock AI (Default)

Tidak memerlukan API key. Cocok untuk development dan testing.

```dart
// Di lib/main.dart
final aiService = AiServiceFactory.create(
  useMock: true,
);
```

### Mode 2: OpenAI Integration

Memerlukan API key dari OpenAI.

```dart
// Di lib/main.dart
final aiService = AiServiceFactory.create(
  useMock: false,
  apiKey: 'YOUR_OPENAI_API_KEY',
  model: 'gpt-3.5-turbo', // atau 'gpt-4'
);
```

### Mendapatkan OpenAI API Key

1. Kunjungi [OpenAI Platform](https://platform.openai.com/)
2. Buat akun atau login
3. Navigasi ke API Keys section
4. Generate new API key
5. Copy dan simpan API key dengan aman

---

## Browser Support

| Browser | Status | Notes |
|---------|--------|-------|
| Chrome  | ✅ Recommended | Best performance |
| Firefox | ✅ Supported | Good performance |
| Safari  | ✅ Supported | iOS/macOS |
| Edge    | ✅ Supported | Chromium-based |

---

## Performance Tips

1. **Use Release Mode** untuk production:
```bash
flutter run -d chrome --release
```

2. **Optimize Images**: Compress images sebelum digunakan

3. **Lazy Loading**: Load data secara bertahap

4. **Web Renderer**:
```bash
# HTML renderer (smaller bundle)
flutter run -d chrome --web-renderer html

# CanvasKit renderer (better performance)
flutter run -d chrome --web-renderer canvaskit
```

---

## Dokumentasi Tambahan

📖 **Dokumentasi Lengkap:**
- [QUICK_START.md](QUICK_START.md) - Panduan cepat memulai
- [WEB_SETUP.md](WEB_SETUP.md) - Setup web lengkap
- [DEPLOYMENT_SUMMARY.md](DEPLOYMENT_SUMMARY.md) - Summary deployment
- [FIXES_APPLIED.md](FIXES_APPLIED.md) - Daftar perbaikan
- [PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md) - Struktur project detail

---

## Fitur yang Tidak Tersedia di Web

❌ **Local Notifications** - Push notifications tidak support di web
❌ **File System Access** - Akses file system terbatas
❌ **SQLite Database** - Diganti dengan SharedPreferences
❌ **Background Tasks** - Background processing terbatas

---

## Next Steps & Improvements

### Recommended:
1. ✨ Add PWA support (Service Worker)
2. 🌙 Add dark mode
3. 🌍 Add multi-language support (i18n)
4. 📊 Add more statistics and charts
5. 🔔 Add web notifications (if supported)
6. 💾 Add export/import functionality (JSON/CSV)
7. 🎨 Add theme customization
8. 📱 Improve mobile responsiveness

### Optional:
- User authentication (Firebase Auth)
- Cloud sync (Firebase/Supabase)
- Real AI integration (OpenAI/Gemini)
- Calendar integration
- Collaboration features
- Recurring schedules
- Reminder notifications

---

## Resources

- [Flutter Documentation](https://docs.flutter.dev)
- [Flutter Widget Catalog](https://docs.flutter.dev/ui/widgets)
- [Provider Package](https://pub.dev/packages/provider)
- [Shared Preferences](https://pub.dev/packages/shared_preferences)
- [OpenAI API](https://platform.openai.com/docs)

---

## Contributing

1. Fork repository
2. Buat branch baru (`git checkout -b feature/nama-fitur`)
3. Commit perubahan (`git commit -am 'Add fitur baru'`)
4. Push ke branch (`git push origin feature/nama-fitur`)
5. Buat Pull Request

---

## License

MIT License - lihat [LICENSE](LICENSE) untuk detail.

---

## Kontak & Support

Untuk pertanyaan atau saran, silakan buat issue di repository ini.

---

## Selamat! 🎉

Anda telah berhasil membuat aplikasi Schedule Generator AI dengan Flutter!

### Quick Commands Recap:

```bash
# Setup
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs

# Run
flutter run -d chrome --web-port=8080

# Build
flutter build web --release

# Test
flutter test
```

**URL Aplikasi**: http://localhost:8080

---

**Arif Budi Atmaja, S.Kom**

*Last Updated: March 5, 2026*
*Flutter Version: 3.38.3*
*Dart Version: 3.10.1*
