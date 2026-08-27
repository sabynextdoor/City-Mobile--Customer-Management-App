import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_colors.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopNameCtrl = TextEditingController();
  final _ownerNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();
  final _gstCtrl = TextEditingController();
  final _footerCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _footerCtrl.text = 'Thank you for your business.';
  }

  @override
  void dispose() {
    _shopNameCtrl.dispose(); _ownerNameCtrl.dispose(); _phoneCtrl.dispose();
    _addressCtrl.dispose(); _emailCtrl.dispose(); _upiCtrl.dispose();
    _gstCtrl.dispose(); _footerCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final p = context.read<AppProvider>();
    final updated = p.shopSettings.copyWith(
      shopName: _shopNameCtrl.text.trim(),
      ownerName: _ownerNameCtrl.text.trim(),
      phoneNumber: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      upiId: _upiCtrl.text.trim(),
      gstin: _gstCtrl.text.trim(),
      invoiceFooterMessage: _footerCtrl.text.trim(),
    );
    await p.updateShopSettings(updated);
    setState(() => _saving = false);
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionDuration: const Duration(milliseconds: 500),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 12),
              Center(child: Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8)),
                  ],
                ),
                child: const Center(child: Text('CM', style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -1,
                ))),
              )),
              const SizedBox(height: 24),
              Center(child: Text('Welcome to City Mobile', style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.w800, color: cs.onSurface, letterSpacing: -0.5,
              ))),
              const SizedBox(height: 6),
              Center(child: Text('Set up your shop to get started', style: TextStyle(
                fontSize: 14, color: cs.onSurfaceVariant,
              ))),
              const SizedBox(height: 28),

              _section('Shop Profile'),
              _field(_shopNameCtrl, 'Shop Name *'),
              _field(_ownerNameCtrl, 'Owner Name'),
              _field(_phoneCtrl, 'Phone Number', keyboard: TextInputType.phone),
              _field(_addressCtrl, 'Shop Address', maxLines: 2),
              _field(_emailCtrl, 'Email', keyboard: TextInputType.emailAddress),

              const SizedBox(height: 20),
              _section('Payments & Billing'),
              _field(_upiCtrl, 'UPI ID'),
              _field(_gstCtrl, 'GSTIN (optional)'),
              _field(_footerCtrl, 'Invoice Footer Message', maxLines: 2),

              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity, height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6)),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _saving ? null : _finish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _saving
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Start Using City Mobile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(child: Text('You can change these anytime in Settings', style: TextStyle(
                fontSize: 12, color: AppColors.textMuted,
              ))),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _section(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(t, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.3)),
  );

  Widget _field(TextEditingController c, String label, {TextInputType? keyboard, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c, keyboardType: keyboard, maxLines: maxLines,
        validator: label.contains('*') ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null : null,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
