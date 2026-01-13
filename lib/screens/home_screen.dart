import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/reminder.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import 'add_reminder_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final DatabaseService _dbService = DatabaseService();
  final NotificationService _notificationService = NotificationService();

  List<Reminder> _upcomingReminders = [];
  List<Reminder> _completedReminders = [];
  bool _isLoading = true;
  bool _hasPermissions = false;

  // Warna tema (Bisa dipindahkan ke file theme terpisah)
  final Color _primaryColor = const Color(0xFF4A86F7);
  final Color _backgroundColor = const Color(0xFFF5F7FA);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _checkPermissions();
    _loadReminders();
  }

  Future<void> _checkPermissions() async {
    final hasPermissions = await _notificationService.checkPermissions();
    setState(() {
      _hasPermissions = hasPermissions;
    });
  }

  Future<void> _loadReminders() async {
    setState(() => _isLoading = true);
    final upcoming = await _dbService.getUpcomingReminders();
    final completed = await _dbService.getCompletedReminders();
    setState(() {
      _upcomingReminders = upcoming;
      _completedReminders = completed;
      _isLoading = false;
    });
  }

  Future<void> _toggleComplete(Reminder reminder) async {
    final updated = reminder.copyWith(isCompleted: !reminder.isCompleted);
    await _dbService.updateReminder(updated);
    if (updated.isCompleted) {
      await _notificationService.cancelNotification(reminder.id!);
    } else {
      await _notificationService.scheduleNotification(updated);
    }
    await _loadReminders();
  }

  Future<void> _deleteReminder(Reminder reminder) async {
    await _notificationService.cancelNotification(reminder.id!);
    await _dbService.deleteReminder(reminder.id!);
    await _loadReminders();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Reminder deleted'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'My Reminders',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w800,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline_rounded, color: Colors.grey[600]),
            onPressed: () => _showPermissionsDialog(),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(25),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                color: _primaryColor,
                boxShadow: [
                  BoxShadow(
                    color: _primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                ],
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.grey.shade600,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'Upcoming'),
                Tab(text: 'Completed'),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (!_hasPermissions) _buildPermissionWarning(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildRemindersList(_upcomingReminders, false),
                _buildRemindersList(_completedReminders, true),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddReminder(),
        backgroundColor: _primaryColor,
        elevation: 4,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'New Reminder',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildPermissionWarning() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFCC80)),
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications_off_outlined, color: Colors.orange),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Enable notifications to get alerts',
              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: () async {
              await _notificationService.initialize();
              await _checkPermissions();
            },
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  Widget _buildRemindersList(List<Reminder> reminders, bool isCompleted) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: _primaryColor));
    }

    if (reminders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 5,
                  )
                ],
              ),
              child: Icon(
                isCompleted
                    ? Icons.task_alt_rounded
                    : Icons.event_note_rounded,
                size: 64,
                color: Colors.grey.shade300,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isCompleted ? 'No completed tasks yet' : 'You are all caught up!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isCompleted
                  ? 'Finish some tasks to see them here'
                  : 'Create a new reminder to get started',
              style: TextStyle(color: Colors.grey.shade400),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadReminders,
      color: _primaryColor,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        itemCount: reminders.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final reminder = reminders[index];
          return _buildModernCard(reminder);
        },
      ),
    );
  }

  Widget _buildModernCard(Reminder reminder) {
    final dayFormat = DateFormat('dd');
    final monthFormat = DateFormat('MMM');
    final timeFormat = DateFormat('HH:mm');
    final isPast = reminder.isPast && !reminder.isCompleted;

    // Tampilan Geser (Swipe) untuk Delete
    return Dismissible(
      key: Key(reminder.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(Icons.delete_outline_rounded, color: Colors.red.shade700),
      ),
      confirmDismiss: (direction) async {
        _showDeleteConfirmation(reminder);
        return false; // Kita handle delete di dialog
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: InkWell(
          onTap: () => _navigateToAddReminder(reminder: reminder),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // 1. DATE BOX (Left Side)
                Container(
                  width: 50,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isPast
                        ? Colors.red.shade50
                        : (reminder.isCompleted
                            ? Colors.grey.shade100
                            : _primaryColor.withOpacity(0.1)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        monthFormat.format(reminder.dateTime).toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isPast
                              ? Colors.red
                              : (reminder.isCompleted
                                  ? Colors.grey
                                  : _primaryColor),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        dayFormat.format(reminder.dateTime),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: isPast
                              ? Colors.red
                              : (reminder.isCompleted
                                  ? Colors.grey
                                  : Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 16),

                // 2. CONTENT
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              reminder.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: reminder.isCompleted
                                    ? Colors.grey
                                    : Colors.black87,
                                decoration: reminder.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (reminder.category != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                reminder.category!,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (reminder.description != null &&
                          reminder.description!.isNotEmpty)
                        Text(
                          reminder.description!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 14,
                            color: isPast ? Colors.red : Colors.grey.shade400,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            timeFormat.format(reminder.dateTime),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isPast ? Colors.red : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 3. CHECKBOX (Custom Style)
                const SizedBox(width: 8),
                Transform.scale(
                  scale: 1.2,
                  child: Checkbox(
                    value: reminder.isCompleted,
                    onChanged: (_) => _toggleComplete(reminder),
                    activeColor: Colors.green,
                    shape: const CircleBorder(),
                    side: BorderSide(color: Colors.grey.shade300, width: 2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(Reminder reminder) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Reminder?'),
        content: const Text(
            'This action cannot be undone. Do you really want to remove this reminder?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteReminder(reminder);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showPermissionsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Required Permissions'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _permissionItem('Notifications', _hasPermissions, Icons.notifications),
            const SizedBox(height: 12),
            _permissionItem('Exact Alarms', _hasPermissions, Icons.alarm),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Widget _permissionItem(String name, bool granted, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: granted ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.black54),
          const SizedBox(width: 12),
          Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w500))),
          Icon(
            granted ? Icons.check_circle : Icons.cancel,
            color: granted ? Colors.green : Colors.red,
            size: 20,
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToAddReminder({Reminder? reminder}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddReminderScreen(reminder: reminder),
      ),
    );
    if (result == true) {
      await _loadReminders();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}