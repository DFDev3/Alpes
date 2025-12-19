import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../widgets/app_drawer.dart';

class UserProfile {
  String id;
  String name;
  String email;
  String nationality;
  String? emergencyContact;
  String? phone;
  String? role;
  String? avatar;
  String? createdAt;
  bool? consent;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.nationality,
    this.emergencyContact,
    this.phone,
    this.role,
    this.avatar,
    this.createdAt,
    this.consent,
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
  late UserProfile baseUser;
  late UserProfile editedUser;
  // Editing removed for now; focusing on displaying fetched data
  bool isEditing = false; // edit mode toggle
  bool _loading = true;
  bool _saving = false;
  String _editName = '';
  String _editEmail = '';
  String _editPhone = '';
  bool _editConsent = false;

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

  @override
  void initState() {
    super.initState();
    // Start with passed user as fallback
    baseUser = widget.user;
    editedUser = _clone(baseUser);
    // Try to load cached currentUser immediately
    final auth = AuthService();
    final cached = auth.currentUser;
    if (cached != null) {
      baseUser = _fromCurrentUser(cached, fallback: baseUser);
      editedUser = _clone(baseUser);
    }
    // Fetch fresh profile from API if logged in
    if (auth.isLoggedIn) {
      _fetchMe();
    } else {
      _loading = false;
    }
  }

  String? _editAvatar;

  void _beginEdit() {
    setState(() {
      _editName = baseUser.name;
      _editEmail = baseUser.email;
      _editPhone = baseUser.phone ?? '';
      _editConsent = baseUser.consent == true;
      _editAvatar = baseUser.avatar;
      isEditing = true;
    });
  }

  void _cancelEdit() {
    setState(() {
      isEditing = false;
      _editName = '';
      _editEmail = '';
      _editPhone = '';
      _editConsent = baseUser.consent == true;
      _editAvatar = null;
    });
  }

  void _saveChanges() {
    setState(() => _saving = true);
    UserService()
        .updateCurrentUser(
          name: _editName,
          email: _editEmail,
          phone: _editPhone,
          consent: _editConsent,
          avatar: _editAvatar,
        )
        .then((data) {
      if (!mounted) return;
      setState(() {
        baseUser = _fromCurrentUser(data, fallback: baseUser);
        baseUser.phone = data['phone']?.toString() ?? baseUser.phone;
        baseUser.consent = data['consentimiento_informado'] is bool
            ? data['consentimiento_informado']
            : baseUser.consent;
        baseUser.avatar = data['avatar']?.toString() ?? baseUser.avatar;
        isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    }).catchError((e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
      }
    }).whenComplete(() {
      if (mounted) setState(() => _saving = false);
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
      drawer: const AppDrawer(currentRoute: '/profile'),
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
                      Builder(
                        builder: (context) => IconButton(
                          onPressed: () {
                            Scaffold.of(context).openDrawer();
                          },
                          icon: const Icon(Icons.menu, color: Colors.white),
                        ),
                      ),
                      const Text(
                        'My Profile',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: widget.onBack,
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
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
                          _avatarWidget(),
                          const SizedBox(height: 12),
                          Text(baseUser.name,
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.calendar_today,
                                  size: 16, color: Colors.grey),
                              const SizedBox(width: 6),
                                Text(_memberSince(),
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
                          if (_loading)
                            const LinearProgressIndicator(minHeight: 2),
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
                                  onPressed: _beginEdit,
                                  icon: const Icon(Icons.edit, size: 16),
                                  label: const Text('Edit Profile'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          if (!isEditing) ...[
                            _infoRow(Icons.person, 'Name', baseUser.name),
                            _infoRow(Icons.email, 'Email', baseUser.email),
                            _infoRow(Icons.phone, 'Phone', baseUser.phone ?? '-'),
                            _infoRow(Icons.badge, 'Role', baseUser.role ?? '-'),
                            _infoRow(
                                Icons.verified_user,
                                'Consent',
                                baseUser.consent == true
                                    ? 'Granted'
                                    : 'Not Granted'),
                            if (baseUser.createdAt != null)
                              _infoRow(Icons.calendar_month, 'Created',
                                  baseUser.createdAt!.split('T').first),
                          ] else ...[
                            _editField(
                              label: 'Name',
                              initial: _editName,
                              icon: Icons.person,
                              onChanged: (v) => _editName = v,
                            ),
                            _editField(
                              label: 'Email',
                              initial: _editEmail,
                              icon: Icons.email,
                              keyboard: TextInputType.emailAddress,
                              onChanged: (v) => _editEmail = v,
                            ),
                            _editField(
                              label: 'Phone',
                              initial: _editPhone,
                              icon: Icons.phone,
                              keyboard: TextInputType.phone,
                              onChanged: (v) => _editPhone = v,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  const Icon(Icons.verified_user,
                                      color: Colors.green, size: 18),
                                  const SizedBox(width: 8),
                                  const Text('Consent',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  const Spacer(),
                                  Switch(
                                      value: _editConsent,
                                      onChanged: (v) =>
                                          setState(() => _editConsent = v)),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: const [
                                      Icon(Icons.image,
                                          color: Colors.green, size: 18),
                                      SizedBox(width: 8),
                                      Text('Avatar',
                                          style: TextStyle(
                                              fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      if (_editAvatar != null && _editAvatar!.isNotEmpty)
                                        CircleAvatar(
                                          radius: 30,
                                          backgroundImage: NetworkImage(
                                            _resolveAvatarUrl(_editAvatar!)!,
                                          ),
                                        )
                                      else
                                        CircleAvatar(
                                          radius: 30,
                                          backgroundColor: Colors.green.shade600,
                                          child: Text(
                                            _getInitials(baseUser.name),
                                            style: const TextStyle(
                                                fontSize: 18, color: Colors.white),
                                          ),
                                        ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: _showAvatarPicker,
                                          icon: const Icon(Icons.edit, size: 16),
                                          label: const Text('Change Avatar'),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: Colors.green,
                                          ),
                                        ),
                                      ),
                                      if (_editAvatar != null && _editAvatar!.isNotEmpty)
                                        IconButton(
                                          onPressed: () => setState(() => _editAvatar = null),
                                          icon: const Icon(Icons.close, size: 20),
                                          tooltip: 'Remove',
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],

                          if (isEditing)
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed:
                                          _saving ? null : _saveChanges,
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green),
                                      child: _saving
                                          ? const SizedBox(
                                              height: 20,
                                              width: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor:
                                                    AlwaysStoppedAnimation(
                                                        Colors.white),
                                              ),
                                            )
                                          : const Text('Save Changes'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed:
                                          _saving ? null : _cancelEdit,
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

  UserProfile _clone(UserProfile u) => UserProfile(
        id: u.id,
        name: u.name,
        email: u.email,
        nationality: u.nationality,
        emergencyContact: u.emergencyContact,
      phone: u.phone,
      role: u.role,
      avatar: u.avatar,
      createdAt: u.createdAt,
      consent: u.consent,
      );

  UserProfile _fromCurrentUser(Map<String, dynamic> m, {required UserProfile fallback}) {
    String name = (m['nombre'] ?? '').toString().trim();
    if (name.isEmpty) {
      final first = (m['first_name'] ?? '').toString().trim();
      final last = (m['last_name'] ?? '').toString().trim();
      name = [first, last].where((e) => e.isNotEmpty).join(' ');
      if (name.isEmpty) name = (m['email'] ?? fallback.name).toString();
    }
    return UserProfile(
      id: (m['user_id'] ?? m['id'] ?? fallback.id).toString(),
      name: name,
      email: (m['email'] ?? fallback.email).toString(),
      nationality: fallback.nationality,
      emergencyContact: fallback.emergencyContact,
      phone: (m['phone'] ?? fallback.phone)?.toString(),
      role: (m['role'] ?? fallback.role)?.toString(),
      avatar: (m['avatar'] ?? fallback.avatar)?.toString(),
      createdAt: (m['created_at'] ?? fallback.createdAt)?.toString(),
      consent: m['consentimiento_informado'] is bool ? m['consentimiento_informado'] : fallback.consent,
    );
  }

  Future<void> _fetchMe() async {
    setState(() => _loading = true);
    try {
      final me = await UserService().fetchCurrentUser();
      if (!mounted) return;
      setState(() {
        baseUser = _fromCurrentUser(me, fallback: baseUser);
        editedUser = _clone(baseUser);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _editField({
    required String label,
    required String initial,
    required IconData icon,
    TextInputType keyboard = TextInputType.text,
    required ValueChanged<String> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                TextFormField(
                  initialValue: initial,
                  keyboardType: keyboard,
                  onChanged: onChanged,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String? _resolveAvatarUrl(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final trimmed = raw.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    // Django ImageField returns relative path from MEDIA_ROOT
    // Examples: "avatars/avatar_cropped.png" or "/media/avatars/avatar_cropped.png"
    final base = AuthService().baseUrl.split('/api').first; // http://127.0.0.1:8000
    
    // If already starts with /media/, just prepend base
    if (trimmed.startsWith('/media/')) {
      return base + trimmed;
    }
    
    // If starts with /, prepend base
    if (trimmed.startsWith('/')) {
      return base + trimmed;
    }
    
    // Otherwise, it's a relative path from MEDIA_ROOT (e.g., "avatars/avatar_cropped.png")
    // Prepend /media/
    return '$base/media/$trimmed';
  }

  Widget _avatarWidget() {
    final url = _resolveAvatarUrl(baseUser.avatar);
    if (url == null) {
      return CircleAvatar(
        radius: 45,
        backgroundColor: Colors.green.shade600,
        child: Text(
          _getInitials(baseUser.name),
          style: const TextStyle(fontSize: 28, color: Colors.white),
        ),
      );
    }
    return GestureDetector(
      onTap: () => _showFullImage(url),
      child: Hero(
        tag: 'profile-avatar-hero',
        child: CircleAvatar(
          radius: 45,
          backgroundColor: Colors.grey.shade200,
          child: ClipOval(
            child: Image.network(
              url,
              width: 90,
              height: 90,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return SizedBox(
                  width: 90,
                  height: 90,
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      value: progress.expectedTotalBytes != null
                          ? progress.cumulativeBytesLoaded /
                              progress.expectedTotalBytes!
                          : null,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stack) => Container(
                color: Colors.green.shade600,
                alignment: Alignment.center,
                child: Text(
                  _getInitials(baseUser.name),
                  style: const TextStyle(fontSize: 28, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showFullImage(String url) {
    showDialog(
      context: context,
      builder: (ctx) => GestureDetector(
        onTap: () => Navigator.pop(ctx),
        child: Container(
          color: Colors.black.withValues(alpha: 0.85),
          alignment: Alignment.center,
          child: Hero(
            tag: 'profile-avatar-hero',
            child: InteractiveViewer(
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (c, e, s) => const Icon(Icons.broken_image, color: Colors.white, size: 64),
              ),
            ),
          ),
        ),
      ),
    );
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
                    final isSelected = _editAvatar == avatarPath;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _editAvatar = avatarPath);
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
                            _resolveAvatarUrl(avatarPath)!,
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

Widget _infoRow(IconData icon, String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.green, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(color: Colors.black87)),
            ],
          ),
        ),
      ],
    ),
  );
}
