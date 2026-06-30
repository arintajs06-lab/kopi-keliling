import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kopi_keliling_app/constants.dart';
import 'package:kopi_keliling_app/models/driver_account.dart';
import 'package:kopi_keliling_app/store/app_store.dart';
import 'package:kopi_keliling_app/widgets/common_widgets.dart';

class AdminDriversScreen extends StatelessWidget {
  const AdminDriversScreen({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final accounts = store.driverAccounts;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kelola Akun Driver',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tambah, ubah, atau hapus akun driver',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: accounts.isEmpty
                    ? const Center(child: Text('Belum ada driver terdaftar.'))
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: accounts.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final driver = accounts[index];
                          return _DriverAccountCard(
                            driver: driver,
                            onEdit: () => _openForm(context, driver: driver),
                            onDelete: () => _confirmDelete(context, driver),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _openForm(context),
                    icon: const Icon(Icons.person_add_outlined),
                    label: const Text('Tambah Driver Baru'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openForm(BuildContext context, {DriverAccount? driver}) async {
    final result = await showDialog<DriverAccount>(
      context: context,
      builder: (context) => _DriverFormDialog(existing: driver),
    );
    if (result == null) return;

    final error = driver == null
        ? await store.addDriverAccount(result)
        : await store.updateDriverAccount(result);

    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            driver == null
                ? 'Driver ${result.name} berhasil ditambahkan'
                : 'Data ${result.name} berhasil diperbarui',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, DriverAccount driver) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Driver?'),
        content: Text(
          'Akun ${driver.name} (${driver.email}) akan dihapus beserta data stoknya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final error = await store.deleteDriverAccount(driver.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Driver ${driver.name} dihapus'),
      ),
    );
  }
}

class _DriverAccountCard extends StatelessWidget {
  const _DriverAccountCard({
    required this.driver,
    required this.onEdit,
    required this.onDelete,
  });

  final DriverAccount driver;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return CardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF4E342E),
                child: Text(
                  driver.name.isNotEmpty ? driver.name[0].toUpperCase() : '?',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      driver.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      driver.email,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Hapus',
                onPressed: onDelete,
                icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
              ),
            ],
          ),
          const Divider(height: 20),
          Text(
            'Motor: ${driver.platMotor.isEmpty ? '-' : driver.platMotor}',
            style: const TextStyle(fontSize: 12),
          ),
          Text(
            'Area: ${driver.areaRute.isEmpty ? '-' : driver.areaRute}',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.shield, size: 14, color: Colors.green.shade700),
              const SizedBox(width: 4),
              const Text(
                'PIN keamanan aktif',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DriverFormDialog extends StatefulWidget {
  const _DriverFormDialog({this.existing});

  final DriverAccount? existing;

  @override
  State<_DriverFormDialog> createState() => _DriverFormDialogState();
}

class _DriverFormDialogState extends State<_DriverFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _platCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _pinCtrl;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _emailCtrl = TextEditingController(text: e?.email ?? '');
    _passwordCtrl = TextEditingController(text: e?.password ?? 'driver123');
    _platCtrl = TextEditingController(text: e?.platMotor ?? '');
    _areaCtrl = TextEditingController(text: e?.areaRute ?? '');
    _pinCtrl = TextEditingController(text: e?.securityPin ?? kDefaultDriverPin);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _platCtrl.dispose();
    _areaCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      title: Text(isEdit ? 'Edit Driver' : 'Tambah Driver'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Login',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
                  if (!v.contains('@')) return 'Format email tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _passwordCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.length < 6
                    ? 'Password minimal 6 karakter'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _pinCtrl,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'PIN Keamanan (6 digit)',
                  helperText: 'Wajib diisi driver saat login — rahasiakan',
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
                validator: (v) {
                  if (v == null || v.length != 6) {
                    return 'PIN harus 6 digit angka';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _platCtrl,
                decoration: const InputDecoration(
                  labelText: 'Plat Motor (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _areaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Area Rute (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final account = widget.existing != null
                ? widget.existing!.copyWith(
                    name: _nameCtrl.text.trim(),
                    email: _emailCtrl.text.trim().toLowerCase(),
                    password: _passwordCtrl.text,
                    platMotor: _platCtrl.text.trim(),
                    areaRute: _areaCtrl.text.trim(),
                    securityPin: _pinCtrl.text.trim(),
                  )
                : DriverAccount.createNew(
                    name: _nameCtrl.text.trim(),
                    email: _emailCtrl.text.trim(),
                    password: _passwordCtrl.text,
                    platMotor: _platCtrl.text.trim(),
                    areaRute: _areaCtrl.text.trim(),
                    securityPin: _pinCtrl.text.trim(),
                  );
            Navigator.pop(context, account);
          },
          child: Text(isEdit ? 'Simpan' : 'Tambah'),
        ),
      ],
    );
  }
}
