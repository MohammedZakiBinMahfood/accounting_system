import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/validators/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../provider/auth_provider.dart';

class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({super.key});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final repository = ref.read(authRepositoryProvider);
    final result = await repository.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (mounted) {
      setState(() => _isLoading = false);

      if (result.isFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.failure?.message ?? 'فشل تسجيل الدخول'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _emailController,
            labelText: 'البريد الإلكتروني',
            prefixIcon: const Icon(Icons.email_outlined),
            validator: (val) {
              final req = Validators.required(val);
              if (req != null) return req;
              if (!val!.contains('@')) return 'بريد إلكتروني غير صالح';
              return null;
            },
            readOnly: _isLoading,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _passwordController,
            labelText: 'كلمة المرور',
            prefixIcon: const Icon(Icons.lock_outline),
            validator: Validators.required,
            readOnly: _isLoading,
            obscureText: true,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            onPressed: _login,
            label: 'تسجيل الدخول',
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }
}
