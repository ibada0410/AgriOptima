/// Onboarding and log in / create account.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../state/providers.dart';
import '../../widgets/brand.dart';
import '../../widgets/common.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget point(IconData icon, String text, int order) => Reveal(
      delay: 3 + order,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(Radii.lg),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Row(
          children: [
            IconTile(icon: icon, onDark: true),
            const SizedBox(width: 14),
            Expanded(
              child: Text(text, style: context.text.bodyLarge?.copyWith(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      backgroundColor: nightField,
      body: FieldBackground(
        child: SafeArea(
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 20),
                  const Icon(Icons.spa, color: freshLime),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(l.appTitle, style: context.text.titleLarge?.copyWith(color: Colors.white)),
                  ),
                  IconButton(
                    key: const Key('open-settings'),
                    tooltip: l.settings,
                    icon: const Icon(Icons.settings_outlined, color: Colors.white),
                    onPressed: () => context.push('/settings'),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              const DemoBanner(),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Reveal(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: StatChip(label: l.welcomeKicker, icon: Icons.auto_awesome, onDark: true),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Reveal(
                            delay: 1,
                            child: Text(
                              l.welcomeTitle,
                              style: context.text.displaySmall?.copyWith(color: Colors.white, fontSize: 46),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Reveal(
                            delay: 2,
                            child: Text(
                              l.welcomeBody,
                              style: context.text.bodyLarge?.copyWith(color: const Color(0xFFCFE3C8), fontSize: 17),
                            ),
                          ),
                          const SizedBox(height: 22),
                          point(Icons.water_drop_outlined, l.welcomeSoil, 0),
                          point(Icons.pie_chart_outline, l.welcomePlan, 1),
                          point(Icons.local_shipping_outlined, l.welcomeSell, 2),
                          const SizedBox(height: 26),
                          FilledButton(
                            key: const Key('welcome-register'),
                            style: FilledButton.styleFrom(backgroundColor: freshLime, foregroundColor: nightField),
                            onPressed: () => context.push('/login?mode=register'),
                            child: Text(l.getStarted),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            key: const Key('welcome-login'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.6), width: 1.4),
                            ),
                            onPressed: () => context.push('/login'),
                            child: Text(l.haveAccount),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.register = false});

  final bool register;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  late bool _register = widget.register;
  bool _busy = false;
  bool _hidden = true;
  Object? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = ref.read(authProvider.notifier);
    try {
      final username = _username.text.trim();
      _register
          ? await auth.register(username, _password.text, _name.text.trim())
          : await auth.login(username, _password.text);
      // the router redirects to the home screen once logged in
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AgriScaffold(
      title: _register ? l.register : l.login,
      showSettings: true,
      body: Form(
        key: _form,
        child: PageList(
          children: [
            const SizedBox(height: 12),
            if (_register) ...[
              TextFormField(
                key: const Key('display-name'),
                controller: _name,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l.displayName, prefixIcon: const Icon(Icons.person_outline)),
              ),
              const SizedBox(height: 14),
            ],
            TextFormField(
              key: const Key('username'),
              controller: _username,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(labelText: l.username, prefixIcon: const Icon(Icons.phone_outlined)),
              validator: (v) =>
                  RegExp(r'^[A-Za-z0-9_.+\-@]{3,80}$').hasMatch(v?.trim() ?? '') ? null : l.usernameInvalid,
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('password'),
              controller: _password,
              obscureText: _hidden,
              textDirection: TextDirection.ltr,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: l.password,
                helperText: _register ? l.passwordHint : null,
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _hidden = !_hidden),
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return l.fieldRequired;
                return _register && v.length < 8 ? l.passwordShort : null;
              },
            ),
            const SizedBox(height: 20),
            if (_error != null) ErrorState(error: _error!, compact: true),
            FilledButton(
              key: const Key('auth-submit'),
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 3))
                  : Text(_register ? l.register : l.login),
            ),
            const SizedBox(height: 8),
            TextButton(
              key: const Key('auth-switch'),
              onPressed: () => setState(() {
                _register = !_register;
                _error = null;
              }),
              child: Text(_register ? l.haveAccount : l.noAccount),
            ),
          ],
        ),
      ),
    );
  }
}
