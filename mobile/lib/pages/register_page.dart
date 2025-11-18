import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  bool _obscurePass = true;
  bool _obscurePassConfirm = true;

  String nombre = '';
  String email = '';
  String phone = '';
  String password = '';
  String passwordConfirm = '';
  bool consentimiento = false;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (!consentimiento) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must accept the consent')),
      );
      return;
    }

    setState(() => _loading = true);
    AuthService()
        .register(
          nombre: nombre,
          email: email,
          password: password,
          passwordConfirm: passwordConfirm,
          phone: phone.isEmpty ? null : phone,
          consentimiento: consentimiento,
        )
        .then((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registration successful')),
      );
      Navigator.pushReplacementNamed(context, '/');
    }).catchError((e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    }).whenComplete(() {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E9), Color(0xFFE3F2FD)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Header / Branding
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      children: const [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.green,
                          child: Icon(Icons.terrain, color: Colors.white, size: 40),
                        ),
                        SizedBox(height: 14),
                        Text('Destino Chicamocha',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFF1B5E20))),
                        SizedBox(height: 4),
                        Text('Registro Voluntario de Turistas',
                            style: TextStyle(fontSize: 14, color: Color(0xFF2E7D32))),
                      ],
                    ),
                  ),

                  // Card form
                  Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text('Create Account',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 18),

                            // Full name
                            TextFormField(
                              decoration: _input('Full name', icon: Icons.person),
                              onChanged: (v) => nombre = v,
                              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 12),

                            // Email
                            TextFormField(
                              decoration: _input('Email', icon: Icons.email),
                              keyboardType: TextInputType.emailAddress,
                              onChanged: (v) => email = v,
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Required';
                                final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
                                return ok ? null : 'Invalid email';
                              },
                            ),
                            const SizedBox(height: 12),

                            // Password
                            TextFormField(
                              decoration: _input('Password', icon: Icons.lock, suffix: IconButton(
                                icon: Icon(_obscurePass ? Icons.visibility_off : Icons.visibility),
                                onPressed: () => setState(() => _obscurePass = !_obscurePass),
                              )),
                              obscureText: _obscurePass,
                              onChanged: (v) => password = v,
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Required';
                                if (v.length < 6) return 'Min 6 characters';
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            // Confirm Password
                            TextFormField(
                              decoration: _input('Confirm password', icon: Icons.lock_outline, suffix: IconButton(
                                icon: Icon(_obscurePassConfirm ? Icons.visibility_off : Icons.visibility),
                                onPressed: () => setState(() => _obscurePassConfirm = !_obscurePassConfirm),
                              )),
                              obscureText: _obscurePassConfirm,
                              onChanged: (v) => passwordConfirm = v,
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Required';
                                if (v != password) return 'Passwords do not match';
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            // Phone
                            TextFormField(
                              decoration: _input('Phone (optional)', icon: Icons.phone),
                              keyboardType: TextInputType.phone,
                              onChanged: (v) => phone = v,
                            ),
                            const SizedBox(height: 12),

                            // Consent
                            Row(
                              children: [
                                Checkbox(
                                  value: consentimiento,
                                  onChanged: (v) => setState(() => consentimiento = v ?? false),
                                ),
                                const Expanded(
                                  child: Text(
                                    'I accept the data consent policy',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Submit
                            SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _loading ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green.shade700,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 2,
                                ),
                                child: _loading
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation(Colors.white),
                                        ),
                                      )
                                    : const Text('Create account', style: TextStyle(color: Colors.white, fontSize: 16)),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Login link
                            TextButton(
                              onPressed: () => Navigator.pushNamed(context, '/login'),
                              child: const Text('Already have an account? Log in'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _input(String label, {IconData? icon, Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon) : null,
      suffixIcon: suffix,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }
}
