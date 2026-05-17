import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _dailyReminderKey = 'daily_reminder_enabled';
  static const String _dailyReminderTimeKey = 'daily_reminder_time';
  static const String _budgetWarningKey = 'budget_warning_enabled';

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    _initialized = true;
  }

  Future<bool> get isDailyReminderEnabled async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_dailyReminderKey) ?? false;
  }

  Future<TimeOfDay> get dailyReminderTime async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_dailyReminderTimeKey);
    if (stored != null) {
      final parts = stored.split(':');
      return TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    }
    return const TimeOfDay(hour: 21, minute: 0);
  }

  Future<bool> get isBudgetWarningEnabled async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_budgetWarningKey) ?? true;
  }

  Future<void> setDailyReminderEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dailyReminderKey, enabled);
    if (enabled) {
      await scheduleDailyReminder();
    } else {
      await _plugin.cancel(0);
    }
  }

  Future<void> setDailyReminderTime(TimeOfDay time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _dailyReminderTimeKey, '${time.hour}:${time.minute}');
    if (await isDailyReminderEnabled) {
      await scheduleDailyReminder();
    }
  }

  Future<void> setBudgetWarningEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_budgetWarningKey, enabled);
  }

  Future<void> scheduleDailyReminder() async {
    await initialize();
    final time = await dailyReminderTime;
    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _plugin.periodicallyShow(
      0,
      'Finance Tracker',
      "Don't forget to track your expenses today!",
      RepeatInterval.daily,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily Reminder',
          channelDescription: 'Daily expense tracking reminder',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> showBudgetWarning({
    required String category,
    required double spent,
    required double limit,
    required double percentage,
  }) async {
    if (!await isBudgetWarningEnabled) return;
    await initialize();

    await _plugin.show(
      category.hashCode,
      'Budget Warning: $category',
      '$category spending is at ${percentage.toStringAsFixed(0)}% of your monthly budget (₹${spent.toStringAsFixed(0)}/₹${limit.toStringAsFixed(0)})',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'budget_warning',
          'Budget Warnings',
          channelDescription: 'Notifications when budgets are near their limit',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
