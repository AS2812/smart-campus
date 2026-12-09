import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/firebase_setup.dart';
import '../widgets/page_list.dart';

/// Login and registration with email and password.
///
/// Logging in goes straight to Firebase Auth. Registration is handed to
/// [createAccount], which also creates the student's Firestore profile.
/// Once Firebase reports a signed-in user, the app replaces this screen.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.createAccount});

  final Future<void> Function(String email, String password, String name)
  createAccount;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  var _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _registering = false;
  bool _busy = false;
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _switchMode() {
    setState(() {
      // A new form key clears old validation messages but keeps typed text.
      _form = GlobalKey<FormState>();
      _confirm.clear();
      _registering = !_registering;
      _error = null;
    });
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);

    final email = _email.text.trim();
    final password = _password.text;
    try {
      if (_registering) {
        await widget.createAccount(email, password, _name.text.trim());
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _validateEmail(String? value) {
    final text = value!.trim();
    if (text.isEmpty) return 'Enter your email address.';
    if (!_emailPattern.hasMatch(text)) return 'Enter a valid email address.';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value!.isEmpty) return 'Enter your password.';
    if (_registering && value.length < 6) {
      return 'Use at least 6 characters.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = _registering ? 'Create account' : 'Log in';

    return Scaffold(
      appBar: AppBar(title: const Text('Smart Campus')),
      body: Form(
        key: _form,
        child: AutofillGroup(
          child: PageList(
            children: [
              Text(title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 20),
              if (_registering) ...[
                TextFormField(
                  controller: _name,
                  enabled: !_busy,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  maxLength: 100,
                  validator: (value) =>
                      value!.trim().isEmpty ? 'Enter your name.' : null,
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _email,
                enabled: !_busy,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                validator: _validateEmail,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _password,
                enabled: !_busy,
                obscureText: !_showPassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  helperText: _registering ? 'At least 6 characters' : null,
                  suffixIcon: IconButton(
                    tooltip: _showPassword ? 'Hide password' : 'Show password',
                    icon: Icon(
                      _showPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _showPassword = !_showPassword),
                  ),
                ),
                textInputAction: _registering
                    ? TextInputAction.next
                    : TextInputAction.done,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: [
                  _registering
                      ? AutofillHints.newPassword
                      : AutofillHints.password,
                ],
                validator: _validatePassword,
                onFieldSubmitted: _registering ? null : (_) => _submit(),
              ),
              if (_registering) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _confirm,
                  enabled: !_busy,
                  obscureText: !_showPassword,
                  decoration: const InputDecoration(
                    labelText: 'Confirm password',
                  ),
                  textInputAction: TextInputAction.done,
                  autocorrect: false,
                  enableSuggestions: false,
                  validator: (value) => value != _password.text
                      ? 'Passwords do not match.'
                      : null,
                  onFieldSubmitted: (_) => _submit(),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 16),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              if (_busy)
                const Center(child: CircularProgressIndicator())
              else
                FilledButton(onPressed: _submit, child: Text(title)),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _busy ? null : _switchMode,
                child: Text(
                  _registering
                      ? 'Already have an account? Log in'
                      : 'New student? Create an account',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
