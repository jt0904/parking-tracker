import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';

class ParkingForm extends StatefulWidget {
  const ParkingForm({super.key});

  @override
  State<ParkingForm> createState() => _ParkingFormState();
}

class _ParkingFormState extends State<ParkingForm> {
  final _locationCtrl = TextEditingController();
  int? _selectedPreset;
  bool _showCustom = false;
  final _customCtrl = TextEditingController();

  final _presets = const [
    {'label': '1 Hour', 'min': 60, 'icon': '🕐'},
    {'label': '2 Hours', 'min': 120, 'icon': '🕑'},
    {'label': '3 Hours', 'min': 180, 'icon': '🕒'},
    {'label': '4 Hours', 'min': 240, 'icon': '🕓'},
  ];

  @override
  void dispose() {
    _locationCtrl.dispose();
    _customCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 30),
          const Icon(Icons.local_parking, size: 72, color: Colors.blue),
          const SizedBox(height: 12),
          const Text(
            'Where are you parking?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          const Text(
            'Start a timer and get a 30-min warning before it expires',
            style: TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          // Location field
          TextFormField(
            controller: _locationCtrl,
            decoration: const InputDecoration(
              labelText: 'Parking location (optional)',
              hintText: 'e.g. Level B2, Spot 42',
              prefixIcon: Icon(Icons.location_on_outlined),
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 28),
          const Text(
            'How long?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          // Preset buttons
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.8,
            children: _presets.map((p) {
              final isSelected = _selectedPreset == p['min'];
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? Colors.blue : Colors.grey.shade300,
                    width: isSelected ? 2.5 : 1,
                  ),
                  color: isSelected
                      ? Colors.blue.withOpacity(0.15)
                      : Colors.white,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      setState(() {
                        _selectedPreset = p['min'] as int;
                      });
                      _start(context);
                    },
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            p['icon'] as String,
                            style: const TextStyle(fontSize: 22),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            p['label'] as String,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.blue : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          // Custom duration
          if (!_showCustom)
            TextButton.icon(
              onPressed: () => setState(() => _showCustom = true),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Custom duration'),
            ),
          if (_showCustom) ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _customCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Duration in minutes',
                      suffixText: 'min',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: () {
                    final min = int.tryParse(_customCtrl.text);
                    if (min != null && min > 0) {
                      _start(context, minutes: min);
                    }
                  },
                  child: const Text('Go'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _start(BuildContext context, {int? minutes}) {
    final min = minutes ?? _selectedPreset;
    if (min == null) return;
    context.read<ParkingProvider>().startParking(
          minutes: min,
          location: _locationCtrl.text.trim().isEmpty
              ? null
              : _locationCtrl.text.trim(),
        );
  }
}
