import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import 'services/notification_service.dart';
import 'models/parking_session.dart';
import 'widgets/parking_home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.initialize();
  runApp(const ParkingTrackerApp());
}

class ParkingTrackerApp extends StatelessWidget {
  const ParkingTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ParkingProvider(),
      child: MaterialApp(
        title: 'ParkTimer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          colorSchemeSeed: Colors.blue,
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorSchemeSeed: Colors.blue,
        ),
        themeMode: ThemeMode.system,
        home: const ParkingHome(),
      ),
    );
  }
}

class ParkingProvider extends ChangeNotifier {
  ParkingSession? _session;
  bool get hasActiveSession => _session?.isActive ?? false;
  ParkingSession? get session => _session;

  ParkingProvider() {
    _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('parking_session');
    if (data != null) {
      _session = ParkingSession.fromJson(jsonDecode(data));
      if (!_session!.isActive) {
        _session = null;
        await _saveSession();
      }
      notifyListeners();
    }
  }

  Future<void> _saveSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (_session != null) {
      await prefs.setString('parking_session', jsonEncode(_session!.toJson()));
    } else {
      await prefs.remove('parking_session');
    }
  }

  Future<void> startParking({
    required int minutes,
    String? location,
  }) async {
    if (hasActiveSession) {
      await extendParking(minutes: minutes);
      return;
    }
    _session = ParkingSession(
      startTime: DateTime.now(),
      totalDuration: Duration(minutes: minutes),
      location: location,
    );
    await _saveSession();
    await _scheduleWarningNotification();
    notifyListeners();
  }

  Future<void> extendParking({required int minutes}) async {
    if (_session != null) {
      _session = _session!.extend(minutes: minutes);
      await _saveSession();
      await NotificationService.cancelNotification();
      await _scheduleWarningNotification();
      notifyListeners();
    }
  }

  Future<void> stopParking() async {
    await NotificationService.cancelNotification();
    _session = null;
    await _saveSession();
    notifyListeners();
  }

  Future<void> _scheduleWarningNotification() async {
    if (_session != null && _session!.isActive) {
      final warningTime =
          _session!.endTime.subtract(const Duration(minutes: 30));
      if (warningTime.isAfter(DateTime.now())) {
        final locationText = _session!.location != null && _session!.location!.isNotEmpty
            ? '\n📍 ${_session!.location}'
            : '';
        await NotificationService.scheduleWarning(
          scheduledTime: warningTime,
          message: 'Your parking expires in 30 minutes!$locationText',
        );
      }
    }
  }
}