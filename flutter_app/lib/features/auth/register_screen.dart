import 'package:material_ui/material_ui.dart';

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

  final void Function(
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

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _teamIdController.dispose();
    super.dispose();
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
                        onChanged: (value) =>
                            setState(() => _role = value ?? 'coach'),
                      ),
                      if (_role == 'coach') ...[
                        const SizedBox(height: 16),
                        CustomInput(
                          label: 'Team ID',
                          controller: _teamIdController,
                        ),
                      ],
                      const SizedBox(height: 20),
                      CustomButton(
                        label: 'Register',
                        icon: Icons.app_registration,
                        onPressed: () => widget.onRegister(
                          _nameController.text.trim(),
                          _emailController.text.trim(),
                          _passwordController.text,
                          _role,
                          _role == 'coach'
                              ? _teamIdController.text.trim()
                              : null,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: widget.onBackToLogin,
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
