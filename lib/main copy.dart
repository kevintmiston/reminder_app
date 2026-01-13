import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
// import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
// 1. TAMBAHKAN IMPORT INI
import 'package:intl/date_symbol_data_local.dart'; 
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path; // Pastikan alias ini tetap ada

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. TAMBAHKAN BARIS INI (Wajib untuk format tanggal Indonesia)
  await initializeDateFormatting('id_ID', null);

  await NotificationService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Simple Reminder',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
      ),
      home: const ReminderHomePage(),
    );
  }
}

// --- MODEL DATA & DATABASE HELPER ---
class Reminder {
  final int? id;
  final String title;
  final DateTime time;

  Reminder({this.id, required this.title, required this.time});

  factory Reminder.fromMap(Map<String, dynamic> json) => Reminder(
        id: json['id'],
        title: json['title'],
        time: DateTime.parse(json['time']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'time': time.toIso8601String(),
      };
}

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('reminders.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final pathDb = path.join(dbPath, filePath);
    return await openDatabase(pathDb, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE reminders (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      time TEXT NOT NULL
    )
    ''');
  }

  Future<int> create(Reminder reminder) async {
    final db = await instance.database;
    return await db.insert('reminders', reminder.toMap());
  }

  Future<List<Reminder>> readAllReminders() async {
    final db = await instance.database;
    final result = await db.query('reminders', orderBy: 'time ASC');
    return result.map((json) => Reminder.fromMap(json)).toList();
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete('reminders', where: 'id = ?', whereArgs: [id]);
  }
}

// --- LOGIC NOTIFIKASI ---
class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    // final String timeZoneName = await FlutterTimezone.getLocalTimezone();
    // tz.setLocalLocation(tz.getLocation(timeZoneName));

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(settings);
  }

  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    try {
      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledTime, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'reminder_channel',
            'Reminders',
            channelDescription: 'Channel for reminder notifications',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint("Error scheduling notification: $e");
    }
  }

  static Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }
}

// --- HALAMAN UTAMA ---
class ReminderHomePage extends StatefulWidget {
  const ReminderHomePage({super.key});

  @override
  State<ReminderHomePage> createState() => _ReminderHomePageState();
}

class _ReminderHomePageState extends State<ReminderHomePage> {
  List<Reminder> reminders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _refreshReminders();
  }

  Future<void> _requestPermissions() async {
    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    if (Theme.of(context).platform == TargetPlatform.android) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      await androidImplementation?.requestNotificationsPermission();
    }
  }

  Future<void> _refreshReminders() async {
    setState(() => isLoading = true);
    final data = await DatabaseHelper.instance.readAllReminders();
    setState(() {
      reminders = data;
      isLoading = false;
    });
  }

  Future<void> _addReminder(String title, DateTime time) async {
    final newReminder = Reminder(title: title, time: time);
    final id = await DatabaseHelper.instance.create(newReminder);

    await NotificationService.scheduleNotification(
      id: id,
      title: "Waktunya!",
      body: title,
      scheduledTime: time,
    );

    _refreshReminders();
  }

  Future<void> _deleteReminder(int id) async {
    await DatabaseHelper.instance.delete(id);
    await NotificationService.cancelNotification(id);
    _refreshReminders();
  }

  // PERBAIKAN 1: Hapus parameter Context, gunakan context milik class
  void _showAddSheet() {
    showModalBottomSheet(
      context: context, // Menggunakan context global milik State
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddReminderForm(onSubmit: _addReminder),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Agenda Saya", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : reminders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_busy, size: 80, color: Colors.teal.shade100),
                      const SizedBox(height: 10),
                      Text("Belum ada pengingat", style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reminders.length,
                  itemBuilder: (context, index) {
                    final item = reminders[index];
                    final isOverdue = item.time.isBefore(DateTime.now());

                    return Dismissible(
                      key: Key(item.id.toString()),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        color: Colors.red.shade100,
                        child: Icon(Icons.delete, color: Colors.red.shade700),
                      ),
                      onDismissed: (direction) {
                        _deleteReminder(item.id!);
                      },
                      child: Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: isOverdue ? Colors.grey.shade300 : Colors.teal.shade100,
                            child: Icon(Icons.notifications_active,
                                color: isOverdue ? Colors.grey : Colors.teal),
                          ),
                          title: Text(
                            item.title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              decoration: isOverdue ? TextDecoration.lineThrough : null,
                              color: isOverdue ? Colors.grey : Colors.black87,
                            ),
                          ),
                          subtitle: Text(
                            DateFormat('EEEE, d MMM yyyy • HH:mm', 'id_ID').format(item.time),
                            style: TextStyle(color: Colors.grey[600], fontSize: 13),
                          ),
                          trailing: isOverdue
                              ? const Text("Selesai", style: TextStyle(color: Colors.grey, fontSize: 12))
                              : const Icon(Icons.chevron_right, color: Colors.grey),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSheet, // PERBAIKAN 2: Panggil tanpa tanda kurung ()
        label: const Text("Buat Baru"),
        icon: const Icon(Icons.add_alarm),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
    );
  }
}

// --- FORM TAMBAH ---
class AddReminderForm extends StatefulWidget {
  final Function(String, DateTime) onSubmit;
  const AddReminderForm({super.key, required this.onSubmit});

  @override
  State<AddReminderForm> createState() => _AddReminderFormState();
}

class _AddReminderFormState extends State<AddReminderForm> {
  final _titleController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  // PERBAIKAN 3: Hapus parameter Context
  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context, // Gunakan context global State
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date == null) return;

    if (!mounted) return; // Cek mounted sebelum pakai context lagi

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;

    setState(() {
      _selectedDate = date;
      _selectedTime = time;
    });
  }

  // PERBAIKAN 4: Hapus parameter Context
  void _submit() {
    if (_titleController.text.isEmpty || _selectedDate == null || _selectedTime == null) {
      return;
    }
    final finalDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    if (finalDateTime.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Waktu tidak boleh di masa lalu!")),
      );
      return;
    }

    widget.onSubmit(_titleController.text, finalDateTime);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text("Tambah Pengingat",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _titleController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: "Mau diingatkan apa?",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.edit_note),
            ),
          ),
          const SizedBox(height: 15),
          InkWell(
            onTap: _pickDateTime, // PERBAIKAN 5: Panggil tanpa error
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: Colors.teal),
                  const SizedBox(width: 10),
                  Text(
                    _selectedDate == null
                        ? "Pilih Waktu"
                        : "${DateFormat('d MMM yyyy').format(_selectedDate!)}, ${_selectedTime!.format(context)}",
                    style: TextStyle(
                        fontSize: 16,
                        color: _selectedDate == null ? Colors.grey : Colors.black87,
                        fontWeight: _selectedDate == null
                            ? FontWeight.normal
                            : FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 25),
          ElevatedButton(
            onPressed: _submit, // PERBAIKAN 6: Panggil tanpa error
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Simpan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}