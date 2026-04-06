import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import 'parking_active.dart';
import 'parking_form.dart';

class ParkingHome extends StatelessWidget {
  const ParkingHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🅿️ ParkTimer'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Consumer<ParkingProvider>(
                builder: (context, provider, child) {
                  if (provider.hasActiveSession) {
                    return const ParkingActive();
                  } else {
                    return const ParkingForm();
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
