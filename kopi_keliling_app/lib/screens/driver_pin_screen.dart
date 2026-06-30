import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kopi_keliling_app/constants.dart';
import 'package:kopi_keliling_app/models/app_user.dart';
import 'package:kopi_keliling_app/services/driver_pin_lock.dart';
import 'package:kopi_keliling_app/store/app_store.dart';
import 'package:kopi_keliling_app/widgets/common_widgets.dart';

/// Verifikasi PIN kedua — wajib setelah email/password driver benar.
class DriverPinScreen extends StatefulWidget {
  const DriverPinScreen({
    super.key,
    required this.store,
    required this.user,
    required this.pinLocks,
    required this.onVerified,
    required this.onCancel,
  });

  final AppStore store;
  final AppUser user;
  final DriverPinLockRegistry pinLocks;
  final Future<void> Function() onVerified;
  final VoidCallback onCancel;

  @override
  State<DriverPinScreen> createState() => _DriverPinScreenState();
}

class _DriverPinScreenState extends State<DriverPinScreen> {
  final _pinController = TextEditingController();
  String? _error;

  DriverPinLock get _lock => widget.pinLocks.of(widget.user.id);

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    setState(() => _error = null);

    if (_lock.isLocked) {
      final remaining = _lock.remainingLock;
      setState(() {
        _error = remaining != null
            ? 'Akun terkunci. Coba lagi dalam ${remaining.inMinutes + 1} menit.'
            : 'Akun terkunci sementara.';
      });
      return;
    }

    final account = widget.store.driverForUser(widget.user);
    if (account == null) {
      setState(() => _error = 'Data driver tidak ditemukan. Coba login ulang.');
      return;
    }

    final entered = _pinController.text.trim();
    if (entered.length != 6) {
      setState(() => _error = 'PIN harus 6 digit.');
      return;
    }

    if (entered != account.securityPin) {
      _lock.recordFailure();
      final attemptsLeft = kMaxPinAttempts - _lock.failedAttempts;
      if (_lock.isLocked) {
        setState(() {
          _error =
              'PIN salah 3 kali. Akun dikunci selama $kPinLockMinutes menit.';
          _pinController.clear();
        });
      } else {
        setState(() {
          _error = attemptsLeft > 0
              ? 'PIN salah. Sisa percobaan: $attemptsLeft.'
              : 'PIN salah.';
          _pinController.clear();
        });
      }
      return;
    }

    _lock.reset();
    await widget.onVerified();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _lock.remainingLock;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: CardContainer(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          size: 40,
                          color: Colors.green.shade700,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Verifikasi Keamanan',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                widget.user.name,
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Masukkan PIN 6 digit pribadi Anda.',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                    if (_lock.isLocked && remaining != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE0B2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Terlalu banyak percobaan gagal. '
                          'Coba lagi dalam ${remaining.inMinutes + 1} menit.',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextField(
                      controller: _pinController,
                      enabled: !_lock.isLocked,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 6,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        letterSpacing: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'PIN Keamanan',
                        hintText: '••••••',
                        border: OutlineInputBorder(),
                        counterText: '',
                      ),
                      onSubmitted: (_) => _verify(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _lock.isLocked ? null : _verify,
                        child: const Text('Verifikasi & Masuk'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: widget.onCancel,
                        child: const Text('Batal & Keluar'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Lupa PIN? Hubungi admin untuk reset PIN.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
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
