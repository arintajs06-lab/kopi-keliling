import 'package:flutter/material.dart';
import 'package:kopi_keliling_app/constants.dart';
import 'package:kopi_keliling_app/widgets/common_widgets.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: CardContainer(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.coffee, size: 54),
                    const SizedBox(height: 14),
                    const Text(
                      kSystemName,
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Sistem penjualan kopi keliling yang ringkas, cepat, dan siap dipakai harian.',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onStart,
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Masuk ke Aplikasi'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
