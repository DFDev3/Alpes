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
  String? selectedAvatar;

  static const List<String> avatarOptions = [
    'avatars/1.png',
    'avatars/2.png',
    'avatars/3.png',
    'avatars/4.png',
    'avatars/5.png',
    'avatars/6.png',
    'avatars/7.png',
    'avatars/8.png',
    'avatars/9.png',
    'avatars/10.png',
    'avatars/11.png',
    'avatars/12.png',
    'avatars/13.png',
    'avatars/14.png',
    'avatars/15.png',
    'avatars/16.png',
    'avatars/17.png',
    'avatars/18.png',
    'avatars/19.png',
    'avatars/20.png',
    'avatars/21.png',
    'avatars/22.png',
    'avatars/23.png',
    'avatars/24.png',
    'avatars/25.png',
  ];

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
          avatar: selectedAvatar,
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
                            const SizedBox(height: 16),

                            // Avatar picker section
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: const [
                                    Icon(Icons.face, color: Colors.green, size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      'Choose your avatar (optional)',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  height: 80,
                                  child: selectedAvatar == null
                                      ? Center(
                                          child: OutlinedButton.icon(
                                            onPressed: _showAvatarPicker,
                                            icon: const Icon(Icons.add_photo_alternate, size: 18),
                                            label: const Text('Select Avatar'),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: Colors.green,
                                            ),
                                          ),
                                        )
                                      : Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 35,
                                              backgroundImage: NetworkImage(
                                                _buildAvatarUrl(selectedAvatar!),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text('Avatar selected',
                                                      style: TextStyle(fontWeight: FontWeight.w500)),
                                                  const SizedBox(height: 4),
                                                  Text(selectedAvatar!.split('/').last,
                                                      style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: _showAvatarPicker,
                                              icon: const Icon(Icons.edit, size: 20),
                                              tooltip: 'Change',
                                            ),
                                            IconButton(
                                              onPressed: () => setState(() => selectedAvatar = null),
                                              icon: const Icon(Icons.close, size: 20),
                                              tooltip: 'Remove',
                                            ),
                                          ],
                                        ),
                                ),
                              ],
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

  String _buildAvatarUrl(String path) {
    const baseUrl = 'http://127.0.0.1:8000';
    return '$baseUrl/media/$path';
  }

  void _showAvatarPicker() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select an Avatar',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: avatarOptions.length,
                  itemBuilder: (context, index) {
                    final avatarPath = avatarOptions[index];
                    final isSelected = selectedAvatar == avatarPath;
                    return GestureDetector(
                      onTap: () {
                        setState(() => selectedAvatar = avatarPath);
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.green : Colors.grey.shade300,
                            width: isSelected ? 3 : 1,
                          ),
                        ),
                        child: ClipOval(
                          child: Image.network(
                            _buildAvatarUrl(avatarPath),
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => Container(
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.person, color: Colors.grey),
                            ),
                            loadingBuilder: (c, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                color: Colors.grey.shade100,
                                child: Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      value: progress.expectedTotalBytes != null
                                          ? progress.cumulativeBytesLoaded /
                                              progress.expectedTotalBytes!
                                          : null,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
