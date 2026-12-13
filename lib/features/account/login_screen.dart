import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../catalogue/catalogue_model.dart';
import '../collection/collection_model.dart';
import 'auth_model.dart';
import 'widgets/login_fields.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.onAuthenticate});

  final Future<String> Function(String email, String password)? onAuthenticate;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthModel>();
    if (auth.loading) return;

    final ok = await auth.signIn(
      email: _emailController.text,
      password: _passwordController.text,
      onAuthenticate: widget.onAuthenticate,
    );
    if (!ok || !mounted) return;
    _triggerInitialLoads(context);
  }

  void _triggerInitialLoads(BuildContext context) {
    try {
      unawaited(context.read<CatalogueModel>().load());
    } on ProviderNotFoundException {
      return;
    }
    try {
      unawaited(context.read<CollectionModel>().load());
    } on ProviderNotFoundException {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.public, size: 56, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              Text('Travel Planner', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 6),
              const Text('Sign in to browse countries and plan your trips.'),
              const SizedBox(height: 24),
              LoginFields(
                emailController: _emailController,
                passwordController: _passwordController,
                obscurePassword: _obscure,
                onToggleObscure: () => setState(() => _obscure = !_obscure),
                onSubmit: () => unawaited(_submit()),
              ),
              if (auth.error != null) ...[
                const SizedBox(height: 12),
                Text(
                  auth.error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                key: const ValueKey('login-submit-button'),
                onPressed: auth.loading ? null : () => unawaited(_submit()),
                child: auth.loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Sign in'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
