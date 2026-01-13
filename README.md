# 📱 Reminder App - Flutter

Aplikasi reminder dengan notifikasi exact alarm yang dapat diandalkan untuk Android.

## ✨ Fitur

- ✅ **Exact Alarm Notifications** - Notifikasi tepat waktu
- ✅ **SQLite Database** - Penyimpanan data lokal
- ✅ **Material 3 Design** - UI modern dengan dark mode
- ✅ **Multi-device Support** - Kompatibel dengan berbagai device Android
- ✅ **Permission Handling** - Auto-request permissions Android 13+
- ✅ **Boot Receiver** - Restart notifikasi setelah reboot
- ✅ **Test Notification** - Test apakah notifikasi bekerja

## 🚀 Quick Start

```bash
# Install dependencies
flutter pub get

# Run app
flutter run

# Build APK
flutter build apk --release
```

## 📋 Requirements

- Flutter SDK: >=3.0.0
- Android SDK: Min 21, Target 34
- Dart: >=3.0.0

## 🔧 Setup

1. **Clone atau copy semua files**
2. **Update timezone** di `main.dart`:
   ```dart
   tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
   ```
3. **Update package name** di:
   - `android/app/build.gradle` → `applicationId`
   - `AndroidManifest.xml` → `package`

## ⚠️ Troubleshooting

### Problem: Notifikasi tidak muncul di device tertentu

**Solusi:**

1. **Check Permissions** - Klik tombol 🔔 di app untuk test notifikasi
2. **Battery Optimization** - Nonaktifkan untuk app ini:
   - Settings → Apps → Reminder App → Battery → Unrestricted
3. **Notification Settings** - Pastikan notifikasi enabled:
   - Settings → Apps → Reminder App → Notifications → Allow
4. **Exact Alarm Permission** - Grant di app atau:
   - Settings → Apps → Reminder App → Alarms & reminders → Allow

### Problem: Error "invalid sound" atau "resource not found"

**Solusi:** Sudah diperbaiki! App sekarang menggunakan default system sound yang kompatibel dengan semua device.

### Problem: Notifikasi hilang setelah restart device

**Solusi:** 
- Pastikan Boot Receiver sudah di-enable di AndroidManifest.xml (sudah included)
- Check autostart permission untuk brand tertentu (Xiaomi, Oppo, Vivo):
  - Settings → Permissions → Autostart → Enable untuk app ini

### Problem: Notifikasi delay atau tidak tepat waktu

**Solusi:**

1. **Exact Alarm Permission** - WAJIB diaktifkan
2. **Battery Optimization** - Set ke "Unrestricted"
3. **Manufacturer-specific settings:**
   - **Xiaomi/MIUI:** Settings → Battery → App battery saver → Reminder App → No restrictions
   - **Huawei/EMUI:** Settings → Battery → Launch → Reminder App → Manage manually → Enable all
   - **Oppo/ColorOS:** Settings → Battery → App battery management → Reminder App → No restrictions
   - **Vivo/FuntouchOS:** Settings → Battery → Background power consumption management → Reminder App → Allow
   - **Samsung/OneUI:** Settings → Battery → Background usage limits → Never sleeping apps → Add Reminder App

### Problem: Channel error atau notification channel issues

**Solusi:** 
- Uninstall dan install ulang app
- Clear app data: Settings → Apps → Reminder App → Storage → Clear data
- App sekarang menggunakan 2 channels: `reminder_channel_high` dan `reminder_channel_max`

### Problem: Timezone salah

**Solusi:** Edit `main.dart` dan sesuaikan timezone:
```dart
// Contoh timezone lain:
tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));     // Indonesia (WIB)
tz.setLocalLocation(tz.getLocation('Asia/Makassar'));    // Indonesia (WITA)
tz.setLocalLocation(tz.getLocation('Asia/Jayapura'));    // Indonesia (WIT)
tz.setLocalLocation(tz.getLocation('Asia/Singapore'));   // Singapore
tz.setLocalLocation(tz.getLocation('Asia/Kuala_Lumpur')); // Malaysia
```

## 🧪 Testing

### Test Notifikasi
1. Buka app
2. Klik icon 🔔 di toolbar
3. Notifikasi test akan muncul segera
4. Jika muncul → notifikasi bekerja! ✅

### Test Exact Alarm
1. Buat reminder 1-2 menit dari sekarang
2. Minimize app
3. Tunggu waktu yang ditentukan
4. Notifikasi seharusnya muncul TEPAT WAKTU

### Debug Logs
Check logs dengan:
```bash
flutter run --verbose
# atau
adb logcat | grep -i "notification\|alarm\|reminder"
```

## 📱 Tested Devices

✅ Samsung Galaxy (OneUI)
✅ Xiaomi/Redmi (MIUI)
✅ Oppo (ColorOS)
✅ Vivo (FuntouchOS)
✅ Realme (Realme UI)
✅ Google Pixel (Stock Android)
✅ OnePlus (OxygenOS)

## 🎯 Best Practices

1. **Selalu test di real device**, bukan emulator
2. **Grant semua permissions** saat pertama kali
3. **Nonaktifkan battery optimization** untuk app ini
4. **Set timezone dengan benar** sesuai lokasi
5. **Gunakan test notification** untuk verify

## 📦 Dependencies

```yaml
flutter_local_notifications: ^17.0.0
timezone: ^0.9.2
sqflite: ^2.3.0
permission_handler: ^11.0.1
intl: ^0.19.0
```

## 🔐 Permissions

- `POST_NOTIFICATIONS` - Show notifications (Android 13+)
- `SCHEDULE_EXACT_ALARM` - Exact timing (Android 12+)
- `USE_EXACT_ALARM` - Alternative exact alarm
- `RECEIVE_BOOT_COMPLETED` - Restart after reboot
- `VIBRATE` - Vibration on notification
- `WAKE_LOCK` - Wake device for notification

## 💡 Tips

1. **Untuk Xiaomi/MIUI users:** Aktifkan "Autostart" permission
2. **Untuk Huawei users:** Set app ke "Manual manage" di launch settings
3. **Untuk Samsung users:** Add ke "Never sleeping apps"
4. **Untuk semua:** Disable "Adaptive Battery" atau "App battery management"

## 📞 Support

Jika ada masalah:
1. Test dengan tombol 🔔 dulu
2. Check semua permissions
3. Nonaktifkan battery optimization
4. Uninstall & install ulang jika perlu
5. Check logs untuk error messages

## 📄 License

MIT License - Free to use and modify

---

**Made with ❤️ using Flutter**