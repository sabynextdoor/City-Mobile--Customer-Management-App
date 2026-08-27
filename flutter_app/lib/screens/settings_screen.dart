import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/shop_settings.dart';
import '../theme/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _shopNameCtrl = TextEditingController();
  final _ownerNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _gstCtrl = TextEditingController();
  bool _editing = false;

  @override
  void initState() { super.initState(); }

  bool _loaded = false;

  void _prefill(s) {
    _shopNameCtrl.text = s.shopName;
    _ownerNameCtrl.text = s.ownerName;
    _phoneCtrl.text = s.phoneNumber;
    _emailCtrl.text = s.email;
    _addressCtrl.text = s.address;
    _gstCtrl.text = s.gstin;
    _loaded = true;
  }

  void _refreshFromProvider() {
    _prefill(context.read<AppProvider>().shopSettings);
  }

  @override
  void dispose() {
    _shopNameCtrl.dispose(); _ownerNameCtrl.dispose(); _phoneCtrl.dispose();
    _emailCtrl.dispose(); _addressCtrl.dispose(); _gstCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final p = context.read<AppProvider>();
    final updated = p.shopSettings.copyWith(
      shopName: _shopNameCtrl.text.trim(),
      ownerName: _ownerNameCtrl.text.trim(),
      phoneNumber: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      gstin: _gstCtrl.text.trim(),
    );
    await p.updateShopSettings(updated);
    setState(() => _editing = false);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Settings saved'), backgroundColor: AppColors.success,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final s = p.shopSettings;
    if (!_loaded && (s.ownerName.isNotEmpty || s.phoneNumber.isNotEmpty || s.gstin.isNotEmpty)) {
      _prefill(s);
    }
    return _build(context, s);
  }

  Widget _build(BuildContext context, s) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Settings', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cs.onSurface, letterSpacing: -0.5)),
        const SizedBox(height: 24),

        // Shop Profile
        _section('Shop Profile'),
        const SizedBox(height: 12),
        _field(_shopNameCtrl, 'Shop Name'),
        _field(_ownerNameCtrl, 'Owner Name'),
        _field(_phoneCtrl, 'Phone', keyboard: TextInputType.phone),
        _field(_emailCtrl, 'Email', keyboard: TextInputType.emailAddress),
        _field(_addressCtrl, 'Address', maxLines: 2),
        _field(_gstCtrl, 'GSTIN'),

        if (_editing) ...[
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: OutlinedButton(
              onPressed: () => setState(() { _editing = false; _prefill(context.read<AppProvider>().shopSettings); }),
              child: const Text('Cancel'),
            )),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(
              onPressed: _save,
              child: const Text('Save'),
            )),
          ]),
        ] else
          const SizedBox(height: 8),

        if (!_editing)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _editing = true),
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: const Text('Edit Profile'),
            ),
          ),

        const SizedBox(height: 32),
        _section('Danger Zone'),
        const SizedBox(height: 12),
        _dangerCard(
          'Reset Shop Data',
          'Reset shop settings to defaults. Customer data is safe.',
          Icons.refresh_rounded,
          () => _showConfirmDialog(
            context, 'Reset Shop Data?',
            'Shop settings will reset to defaults. Customers and repairs will NOT be affected.',
            () async {
              final p = context.read<AppProvider>();
              await p.updateShopSettings(ShopSettings());
              _refreshFromProvider();
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Shop data reset'), backgroundColor: AppColors.success));
            },
          ),
        ),
        const SizedBox(height: 8),
        _dangerCard(
          'Delete All Data',
          'Permanently delete all customers, repairs, and settings.',
          Icons.delete_forever_rounded,
          () => _showConfirmDialog(
            context, 'Delete ALL Data?',
            'This cannot be undone. All customers, repairs, and settings will be permanently deleted.',
            () async {
              final p = context.read<AppProvider>();
              await p.clearAll();
              _refreshFromProvider();
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('All data deleted'), backgroundColor: AppColors.danger));
            },
          ),
        ),

        const SizedBox(height: 32),
        // App info
        Center(child: Column(children: [
          Text('City Mobile', style: TextStyle(
            fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary,
          )),
          const SizedBox(height: 4),
          Text('Premium Mobile Shop Manager', style: TextStyle(
            fontSize: 12, color: cs.onSurfaceVariant,
          )),
          const SizedBox(height: 4),
          Text('v1.0.0', style: TextStyle(
            fontSize: 11, color: AppColors.textMuted,
          )),
        ])),
        const SizedBox(height: 80),
      ]),
    );
  }

  Widget _section(String t) => Text(t, style: TextStyle(
    fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.3,
  ));

  Widget _field(TextEditingController c, String label, {TextInputType? keyboard, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c, keyboardType: keyboard, maxLines: maxLines,
        enabled: _editing,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Widget _dangerCard(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.dangerSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.danger.withOpacity(0.15), width: 1),
          ),
          child: Row(children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: AppColors.danger.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: AppColors.danger),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.danger)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            )),
            Icon(Icons.chevron_right_rounded, color: AppColors.danger.withOpacity(0.5), size: 20),
          ]),
        ),
      );
    });
  }

  void _showConfirmDialog(BuildContext context, String title, String message, VoidCallback onConfirm) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () { Navigator.pop(ctx); onConfirm(); },
          child: Text('Confirm', style: TextStyle(color: AppColors.danger))),
      ],
    ));
  }
}
