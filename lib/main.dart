import 'package:flutter/material.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/services.dart'; // Tambahkan ini
import 'services/notification_service.dart';
import 'services/database_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Tambahkan try-catch untuk menangkap error saat inisialisasi
  try {
    // 1. Init Timezone
    tz.initializeTimeZones();
    // Gunakan local device time dulu sebagai fallback aman
    final String timeZoneName = 'Asia/Jakarta'; 
    try {
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      print("Timezone error: $e");
      // Fallback ke UTC jika Jakarta gagal
      tz.setLocalLocation(tz.UTC); 
    }

    // 2. Init Database
    // Pastikan database dibuat/dibuka
    await DatabaseService().database;

    // 3. Init Notifications
    await NotificationService().initialize();

  } catch (e) {
    print("Initialization Error: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reminder App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}