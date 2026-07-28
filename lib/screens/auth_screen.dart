import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../widgets/coffee_background.dart';
import '../widgets/primary_cta.dart';
import 'home_shell.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final auth = context.read<AppState>().auth;
      final appState = context.read<AppState>();
      if (_register) {
        final name = _name.text.trim();
        if (name.length < 2) {
          setState(() {
            _busy = false;
            _error = 'Lütfen adını yaz (en az 2 karakter).';
          });
          return;
        }
        await auth.registerWithEmail(
          _email.text,
          _password.text,
          displayName: name,
        );
      } else {
        await auth.signInWithEmail(_email.text, _password.text);
      }
      await appState.completeOnboarding();
      await appState.syncProfileFromAuth();
      await appState.refreshQuota();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeShell()),
        (_) => false,
      );
    } catch (e) {
      setState(() => _error = 'Giriş yapılamadı. Bilgilerini kontrol et.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _google() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final appState = context.read<AppState>();
      await appState.auth.signInWithGoogle();
      await appState.completeOnboarding();
      await appState.syncProfileFromAuth();
      await appState.refreshQuota();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeShell()),
        (_) => false,
      );
    } catch (_) {
      setState(() => _error = 'Google ile giriş şu an kullanılamıyor.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_register ? 'Kayıt ol' : 'Giriş yap')),
      body: CoffeeBackground(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (_register) ...[
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Adın',
                  hintText: 'Falında nasıl hitap edelim?',
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'E-posta'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Şifre'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 20),
            PrimaryCta(
              label: _register ? 'Hesap oluştur' : 'Giriş yap',
              busy: _busy,
              onPressed: _submit,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy ? null : _google,
              icon: const Icon(Icons.g_mobiledata_rounded),
              label: const Text('Google ile devam et'),
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() => _register = !_register),
              child: Text(
                _register
                    ? 'Zaten hesabın var mı? Giriş yap'
                    : 'Hesabın yok mu? Kayıt ol',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
