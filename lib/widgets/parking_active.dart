import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../main.dart';

class ParkingActive extends StatefulWidget {
  const ParkingActive({super.key});

  @override
  State<ParkingActive> createState() => _ParkingActiveState();
}

class _ParkingActiveState extends State<ParkingActive> {
  late Timer _timer;
  String _remaining = '';
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _updateTimer();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTimer());
  }

  void _updateTimer() {
    final provider = context.read<ParkingProvider>();
    final session = provider.session;
    if (session == null) return;
    setState(() {
      _remaining = session.formattedRemaining;
      _progress = session.progress;
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ParkingProvider>();
    final session = provider.session;
    if (session == null) return const SizedBox.shrink();

    final fmt = DateFormat.jm();
    final dateFormat = DateFormat.MMMd();

    final isExpired = !session.isActive;

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          AnimatedContainer(
            duration: const Duration(seconds: 1),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isExpired
                  ? Colors.red.shade50
                  : Colors.blue.shade50,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isExpired ? Colors.red : Colors.blue,
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  isExpired
                      ? Icons.warning_rounded
                      : Icons.timer_outlined,
                  size: 48,
                  color: isExpired ? Colors.red : Colors.blue,
                ),
                const SizedBox(height: 12),
                Text(
                  _remaining,
                  style: TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.bold,
                    color: isExpired ? Colors.red : Colors.blue,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: _progress,
                  backgroundColor: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                  minHeight: 8,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isExpired ? Colors.red : Colors.blue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (session.location != null)
            _infoCard(
              icon: Icons.location_on_outlined,
              label: 'Location',
              value: session.location!,
            ),
          _infoCard(
            icon: Icons.play_arrow_outlined,
            label: 'Started',
            value: '${dateFormat.format(session.startTime)} at ${fmt.format(session.startTime)}',
          ),
          _infoCard(
            icon: Icons.event_busy_outlined,
            label: 'Expires',
            value: '${dateFormat.format(session.endTime)} at ${fmt.format(session.endTime)}',
          ),
          const SizedBox(height: 32),
          const Text(
            'Extend Parking',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2,
            children: const [
              _ExtendButton(minutes: 30, label: '+30 min'),
              _ExtendButton(minutes: 60, label: '+1 hr'),
              _ExtendButton(minutes: 120, label: '+2 hr'),
            ],
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: _confirmStop,
            icon: const Icon(Icons.stop, color: Colors.red),
            label: const Text(
              'Stop Session',
              style: TextStyle(color: Colors.red, fontSize: 16),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Colors.red),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmStop() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Stop parking session?'),
        content: const Text('This will cancel the active timer and scheduled notification.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
    if (ok == true) {
      if (mounted) await context.read<ParkingProvider>().stopParking();
    }
  }
}

class _ExtendButton extends StatelessWidget {
  final int minutes;
  final String label;
  const _ExtendButton({required this.minutes, required this.label});

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: () =>
          context.read<ParkingProvider>().extendParking(minutes: minutes),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.blue.shade100,
        foregroundColor: Colors.blue.shade900,
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: Text(label, style: const TextStyle(fontSize: 16)),
    );
  }
}
