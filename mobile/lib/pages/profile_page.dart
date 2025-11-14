import 'package:flutter/material.dart';

class UserProfile {
  String id;
  String name;
  String email;
  String nationality;
  String? emergencyContact;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.nationality,
    this.emergencyContact,
  });
}

class ProfilePage extends StatefulWidget {
  final UserProfile user;
  final VoidCallback onBack;
  final VoidCallback onLogout;
  final Function(UserProfile) onUpdateUser;

  const ProfilePage({
    super.key,
    required this.user,
    required this.onBack,
    required this.onLogout,
    required this.onUpdateUser,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late UserProfile editedUser;
  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    editedUser = UserProfile(
      id: widget.user.id,
      name: widget.user.name,
      email: widget.user.email,
      nationality: widget.user.nationality,
      emergencyContact: widget.user.emergencyContact,
    );
  }

  void _saveChanges() {
    widget.onUpdateUser(editedUser);
    setState(() => isEditing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully')),
    );
  }

  void _cancelEdit() {
    setState(() {
      editedUser = widget.user;
      isEditing = false;
    });
  }

  String _getInitials(String name) {
    final parts = name.split(' ');
    return parts.map((n) => n[0]).take(2).join().toUpperCase();
  }

  String _memberSince() {
    final date = DateTime(2024, 1, 15);
    return '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E9), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              children: [
                // Header
                Container(
                  color: Colors.green,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 64),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: widget.onBack,
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      const Text(
                        'My Profile',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),

                // Avatar
                Container(
                  transform: Matrix4.translationValues(0, -40, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 45,
                            backgroundColor: Colors.green.shade600,
                            child: Text(
                              _getInitials(widget.user.name),
                              style: const TextStyle(
                                  fontSize: 28, color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(widget.user.name,
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.calendar_today,
                                  size: 16, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text('Member since ${_memberSince()}',
                                  style: const TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Account info
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Account Info',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                                  Text('Personal information',
                                      style: TextStyle(color: Colors.grey)),
                                ],
                              ),
                              if (!isEditing)
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      setState(() => isEditing = true),
                                  icon: const Icon(Icons.edit, size: 16),
                                  label: const Text('Edit Profile'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Name
                          _buildEditableField(
                            icon: Icons.person,
                            label: 'Name',
                            value: editedUser.name,
                            onChanged: (v) =>
                                setState(() => editedUser.name = v),
                          ),

                          // Email
                          _buildEditableField(
                            icon: Icons.email,
                            label: 'Email',
                            value: editedUser.email,
                            onChanged: (v) =>
                                setState(() => editedUser.email = v),
                          ),

                          // Nationality
                          _buildEditableField(
                            icon: Icons.public,
                            label: 'Nationality',
                            value: editedUser.nationality,
                            onChanged: (v) =>
                                setState(() => editedUser.nationality = v),
                          ),

                          // Emergency Contact
                          _buildEditableField(
                            icon: Icons.phone,
                            label: 'Emergency Contact',
                            value: editedUser.emergencyContact ?? '',
                            onChanged: (v) => setState(
                                () => editedUser.emergencyContact = v),
                          ),

                          if (isEditing)
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _saveChanges,
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green),
                                      child: const Text('Save Changes'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: _cancelEdit,
                                      child: const Text('Cancel'),
                                    ),
                                  ),
                                ],
                              ),
                            )
                        ],
                      ),
                    ),
                  ),
                ),

                // Logout card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  child: Card(
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.redAccent),
                        ),
                        onPressed: () => _showLogoutDialog(context),
                        icon: const Icon(Icons.logout),
                        label: const Text('Logout'),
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

  Widget _buildEditableField({
    required IconData icon,
    required String label,
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: Colors.green, size: 18),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 6),
          isEditing
              ? TextField(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  controller: TextEditingController(text: value),
                  onChanged: onChanged,
                )
              : Padding(
                  padding: const EdgeInsets.only(left: 28),
                  child: Text(value.isEmpty ? '-' : value),
                ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onLogout();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
