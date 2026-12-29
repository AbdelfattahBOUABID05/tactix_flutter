import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/api/api_client.dart';
import 'package:flutter_application_1/core/l10n/app_localizations.dart';
import 'package:flutter_application_1/widgets/custom_button.dart';
import 'package:flutter_application_1/widgets/custom_input.dart';
import 'package:flutter_application_1/widgets/language_switch_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onRegister,
    required this.onBackToLogin,
  });

  final Future<AuthRegistrationResult> Function(
    String name,
    String email,
    String password,
    String role,
    String? teamId,
  ) onRegister;
  final VoidCallback onBackToLogin;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _teamIdController = TextEditingController();
  String _role = 'coach';
  bool _isLoading = false;
  String? _errorMessage;
  String? _infoMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _teamIdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final teamId = _role == 'coach' && _teamIdController.text.trim().isNotEmpty
        ? _teamIdController.text.trim()
        : null;

    String? validationError;
    if (name.isEmpty) {
      validationError = 'Please enter your name';
    } else if (!RegExp(r'^[^@\s]+@[^@\s]+$').hasMatch(email)) {
      validationError = 'Enter a valid email address';
    } else if (password.length < 6) {
      validationError = 'Password must be at least 6 characters';
    }

    if (validationError != null) {
      setState(() {
        _errorMessage = validationError;
        _infoMessage = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      final result = await widget.onRegister(
        name,
        email,
        password,
        _role,
        teamId,
      );
      if (!mounted) return;
      if (result.requiresEmailConfirmation) {
        setState(() {
          _infoMessage = 'Check your email to confirm your account';
        });
      } else if (result.user == null) {
        setState(() {
          _infoMessage = 'Account created. You can now log in';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = authErrorMessage(error));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tactix'),
        actions: const <Widget>[LanguageSwitchButton()],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Create Tactix account'.tr(context),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 20),
                      CustomInput(
                        label: 'Name',
                        controller: _nameController,
                      ),
                      const SizedBox(height: 16),
                      CustomInput(
                        label: 'Email',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      CustomInput(
                        label: 'Password',
                        controller: _passwordController,
                        obscureText: true,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: _role,
                        decoration: InputDecoration(
                          labelText: 'Role'.tr(context),
                        ),
                        items: <DropdownMenuItem<String>>[
                          DropdownMenuItem(
                            value: 'admin',
                            child: Text('admin'.tr(context)),
                          ),
                          DropdownMenuItem(
                            value: 'coach',
                            child: Text('coach'.tr(context)),
                          ),
                        ],
                        onChanged: _isLoading
                            ? null
                            : (value) =>
                                setState(() => _role = value ?? 'coach'),
                      ),
                      if (_role == 'coach') ...[
                        const SizedBox(height: 16),
                        CustomInput(
                          label: 'Team ID',
                          controller: _teamIdController,
                        ),
                      ],
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!.tr(context),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      if (_infoMessage != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          _infoMessage!.tr(context),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      CustomButton(
                        label: _isLoading ? 'Creating account...' : 'Register',
                        icon: Icons.app_registration,
                        onPressed: _isLoading
                            ? null
                            : () => unawaited(_submit()),
                      ),
                      if (_isLoading) ...[
                        const SizedBox(height: 12),
                        const LinearProgressIndicator(),
                      ],
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed:
                              _isLoading ? null : widget.onBackToLogin,
                          child: Text('Back to login'.tr(context)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
