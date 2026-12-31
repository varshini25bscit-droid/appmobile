import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../routes/app_routes.dart';
import '../widgets/responsive_container.dart';
import '../widgets/supply_card.dart';
import '../widgets/supply_share_logo.dart';

/// Responder authentication screen leading into the SupplyShare command shell.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController(text: 'coordinator@supplyshare.org');
  final _passwordCtrl = TextEditingController(text: 'relief2026');
  String _selectedRole = 'Field Coordinator';
  bool _obscurePassword = true;

  static const _roles = [
    'Field Coordinator',
    'Hub Manager',
    'Medical Lead',
    'Volunteer',
  ];

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _signIn() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ResponsiveContainer(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.spaceXl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: SupplyShareLogo(size: 76)),
                    const SizedBox(height: AppConstants.spaceLg),
                    Text(
                      'Responder Sign In',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppConstants.spaceXs),
                    Text(
                      'Access ${AppConstants.appName} dispatch, inventory, and shelter coordination.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppConstants.space2xl),
                    SupplyCard(
                      padding: const EdgeInsets.all(AppConstants.spaceXl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: _selectedRole,
                            decoration: const InputDecoration(
                              labelText: 'Operational Role',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                            items: _roles
                                .map(
                                  (role) => DropdownMenuItem(
                                    value: role,
                                    child: Text(role),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedRole = value);
                              }
                            },
                          ),
                          const SizedBox(height: AppConstants.spaceMd),
                          TextField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Responder Email or ID',
                              prefixIcon: Icon(Icons.mail_outline_rounded),
                            ),
                          ),
                          const SizedBox(height: AppConstants.spaceMd),
                          TextField(
                            controller: _passwordCtrl,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: 'Access Passcode',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppConstants.spaceXl),
                          FilledButton.icon(
                            onPressed: _signIn,
                            icon: const Icon(Icons.login_rounded),
                            label: const Text('Enter Command Center'),
                          ),
                          const SizedBox(height: AppConstants.spaceSm),
                          OutlinedButton.icon(
                            onPressed: _signIn,
                            icon: const Icon(Icons.offline_bolt_outlined),
                            label: const Text('Continue in Offline Field Mode'),
                          ),
                        ],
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
