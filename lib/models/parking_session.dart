import 'dart:math';

class ParkingSession {
  final DateTime startTime;
  final Duration totalDuration;
  final DateTime endTime;
  final String? location;

  const ParkingSession({
    required this.startTime,
    required this.totalDuration,
    required this.endTime,
    this.location,
  });

  factory ParkingSession.startNow(int minutes, {String? location}) {
    final start = DateTime.now();
    return ParkingSession(
      startTime: start,
      totalDuration: Duration(minutes: minutes),
      endTime: start.add(Duration(minutes: minutes)),
      location: location,
    );
  }

  ParkingSession extend({required int minutes}) {
    final now = DateTime.now();
    final newEndTime = endTime.isAfter(now)
        ? endTime.add(Duration(minutes: minutes))
        : now.add(Duration(minutes: minutes));
    return ParkingSession(
      startTime: startTime,
      totalDuration: totalDuration + Duration(minutes: minutes),
      endTime: newEndTime,
      location: location,
    );
  }

  bool get isActive => DateTime.now().isBefore(endTime);

  Duration get remaining {
    if (!isActive) return Duration.zero;
    return endTime.difference(DateTime.now());
  }

  double get progress {
    final total = totalDuration.inSeconds;
    if (total <= 0) return 1.0;
    final elapsed = total - remaining.inSeconds;
    return max(0.0, min(1.0, elapsed / total));
  }

  String get formattedRemaining {
    if (!isActive) return 'EXPIRED';
    final h = remaining.inHours;
    final m = remaining.inMinutes.remainder(60);
    final s = remaining.inSeconds.remainder(60);
    if (h > 0) return '${h}h ${m}m ${s}s';
    return '${m}m ${s}s';
  }

  Map<String, dynamic> toJson() {
    return {
      'startTime': startTime.toIso8601String(),
      'totalDurationSeconds': totalDuration.inSeconds,
      'endTime': endTime.toIso8601String(),
      'location': location,
    };
  }

  factory ParkingSession.fromJson(Map<String, dynamic> json) {
    return ParkingSession(
      startTime: DateTime.parse(json['startTime']),
      totalDuration: Duration(seconds: json['totalDurationSeconds']),
      endTime: DateTime.parse(json['endTime']),
      location: json['location'],
    );
  }
}
