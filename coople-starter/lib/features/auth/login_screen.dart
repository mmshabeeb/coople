import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../app/ui.dart';
import '../../data/repo.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _sent = false, _busy = false;

  String get _e164 => '+91${_phone.text.replaceAll(RegExp(r'\D'), '')}';

  Future<void> _go() async {
    setState(() => _busy = true);
    try {
      final repo = ref.read(repoProvider);
      if (!_sent) {
        await repo.sendOtp(_e164);
        setState(() => _sent = true);
      } else {
        await repo.verifyOtp(_e164, _code.text.trim()); // router redirects on success
      }
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Spacer(),
            Text('coople', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 40, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Meet first. Match later.', style: TextStyle(color: C.muted, fontSize: 16)),
            const SizedBox(height: 32),
            TextField(
              controller: _phone, enabled: !_sent, keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Mobile number', prefixText: '+91 '),
            ),
            if (_sent) ...[
              const SizedBox(height: 12),
              TextField(controller: _code, keyboardType: TextInputType.number, maxLength: 6,
                  decoration: const InputDecoration(labelText: '6-digit code')),
            ],
            const SizedBox(height: 8),
            const Text('Your number is only for login. It is never shown to anyone.',
                style: TextStyle(color: C.muted, fontSize: 12)),
            const Spacer(),
            FilledButton(onPressed: _busy ? null : _go, child: Text(_sent ? 'Verify' : 'Send code')),
          ]),
        ),
      ),
    );
  }
}
