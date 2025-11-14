import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  String name = '';
  String email = '';
  String password = '';
  String nationality = '';
  String emergencyContact = '';
  bool consent = false;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (!consent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must accept the consent')),
      );
      return;
    }

    // Mock registration
    final user = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'name': name,
      'email': email,
      'nationality': nationality,
      'emergencyContact': emergencyContact.isEmpty ? null : emergencyContact,
    };

    print('User registered: $user');
    Navigator.pushReplacementNamed(context, '/login');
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Header
                Column(
                  children: const [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.green,
                      child: Icon(Icons.terrain, color: Colors.white, size: 40),
                    ),
                    SizedBox(height: 16),
                    Text('Destino Chicamocha',
                        style: TextStyle(fontSize: 24, color: Colors.green)),
                    Text('Registro Voluntario de Turistas',
                        style: TextStyle(color: Colors.green)),
                  ],
                ),
                const SizedBox(height: 24),

                // Card form
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            decoration: const InputDecoration(labelText: 'Name'),
                            onChanged: (v) => name = v,
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Required' : null,
                          ),
                          TextFormField(
                            decoration:
                                const InputDecoration(labelText: 'Email'),
                            onChanged: (v) => email = v,
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Required' : null,
                          ),
                          TextFormField(
                            decoration:
                                const InputDecoration(labelText: 'Password'),
                            obscureText: true,
                            onChanged: (v) => password = v,
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Required' : null,
                          ),
                          TextFormField(
                            decoration: const InputDecoration(
                                labelText: 'Nationality'),
                            onChanged: (v) => nationality = v,
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Required' : null,
                          ),
                          TextFormField(
                            decoration: const InputDecoration(
                                labelText: 'Emergency Contact (optional)'),
                            onChanged: (v) => emergencyContact = v,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Checkbox(
                                value: consent,
                                onChanged: (v) =>
                                    setState(() => consent = v ?? false),
                              ),
                              const Expanded(
                                child: Text(
                                  'I accept the data consent policy',
                                  style: TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Register',
                                style: TextStyle(color: Colors.white)),
                          ),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: () =>
                                Navigator.pushNamed(context, '/login'),
                            child: const Text('Already have an account?'),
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
    );
  }
}
