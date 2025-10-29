import 'package:flutter/material.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/data/services/supabase_auth_service.dart';

class RegistrationScreen extends StatefulWidget {
  final VoidCallback onRegistrationSuccess;
  final VoidCallback onLoginPressed;

  const RegistrationScreen({super.key, required this.onRegistrationSuccess, required this.onLoginPressed});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final SupabaseAuthService _authService = SupabaseAuthService();
  bool _isLoading = false;

  Future<void> _signUp() async {
    setState(() {
      _isLoading = true;
    });
    try {
      await _authService.signUp(_emailController.text, _passwordController.text);
      widget.onRegistrationSuccess();
    } catch (e) { // ignore: use_build_context_synchronously
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _signUp,
                    child: const Text('Register'),
                  ),
            TextButton(
              onPressed: widget.onLoginPressed,
              child: const Text('Already have an account? Login'),
            ),
          ],
        ),
      ),
    );
  }
}
