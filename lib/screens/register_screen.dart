import 'package:flutter/material.dart';
import 'package:orvana/core/routes/app_routes.dart';
import 'package:orvana/core/theme/app_colors.dart';
import 'package:orvana/core/utils/validators.dart';
import 'package:orvana/providers/auth_provider.dart';
import 'package:orvana/widgets/custom_button.dart';
import 'package:orvana/widgets/custom_text_field.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      _nameCtrl.text,
      _emailCtrl.text,
      _phoneCtrl.text,
      _passCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.mainShell, (_) => false);
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage!),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء حساب جديد')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                controller: _nameCtrl,
                label: 'الاسم الكامل',
                prefixIcon: const Icon(Icons.person_outline),
                validator: (v) => Validators.requiredField(v, 'الاسم الكامل'),
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _emailCtrl,
                label: 'البريد الإلكتروني',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: const Icon(Icons.email_outlined),
                validator: Validators.email,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _phoneCtrl,
                label: 'رقم الهاتف',
                keyboardType: TextInputType.phone,
                prefixIcon: const Icon(Icons.phone_outlined),
                validator: (v) => Validators.requiredField(v, 'رقم الهاتف'),
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _passCtrl,
                label: 'كلمة المرور',
                obscureText: true,
                prefixIcon: const Icon(Icons.lock_outline),
                validator: Validators.password,
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'إنشاء الحساب',
                isLoading: isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}