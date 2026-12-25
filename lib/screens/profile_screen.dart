import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _isSaving = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = AuthService.currentUser;
    if (user != null) {
      _populateControllers(user);
      final rawId = user['id'];
      final int? userId = rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '');
      if (userId != null) {
        final updated = await AuthService.fetchProfile(userId);
        if (updated != null && mounted) {
          _populateControllers(updated);
        }
      }
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _populateControllers(Map<String, dynamic> user) {
    _firstNameCtrl.text = user['firstName']?.toString() ?? '';
    _lastNameCtrl.text = user['lastName']?.toString() ?? '';
    _phoneCtrl.text = (user['phoneNumber'] ?? user['phone'] ?? '').toString();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final user = AuthService.currentUser;
    final rawId = user?['id'];
    final int? userId = rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '');
    if (userId == null) return;

    setState(() => _isSaving = true);
    final success = await AuthService.updateProfile(userId, {
      'firstName': _firstNameCtrl.text.trim(),
      'lastName': _lastNameCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      'phoneNumber': _phoneCtrl.text.trim(),
    });

    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Profile updated successfully.' : 'Failed to update profile. Please try again.'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final fullName = (user != null && (user['firstName'] != null || user['lastName'] != null))
        ? '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'.trim()
        : 'Demo User';
    final email = user?['email'] ?? 'user@pickup.com';
    final isDriver = user?['isDriver'] == true;
    final isApproved = user?['isDriverApproved'] == true || user?['driverApprovalStatus'] == 'approved';

    return Scaffold(
      appBar: Navbar(currentRoute: '/profile', isLoggedIn: AuthService.isLoggedIn, userName: fullName),
      endDrawer: MobileDrawer(currentRoute: '/profile', isLoggedIn: AuthService.isLoggedIn),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: ResponsiveContainer(
                maxWidth: 750,
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(color: AppColors.darkNavy.withOpacity(0.08), blurRadius: 24, offset: const Offset(0, 8)),
                    ],
                  ),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.primaryLight,
                        child: Icon(Icons.person, size: 48, color: AppColors.primary),
                      ),
                      const SizedBox(height: 16),
                      Text(fullName.isEmpty ? 'User Profile' : fullName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      Text(email.toString(), style: const TextStyle(color: AppColors.secondaryText)),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),
                      if (_isLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: CircularProgressIndicator(color: AppColors.primary),
                        )
                      else
                        Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _firstNameCtrl,
                                      decoration: const InputDecoration(
                                        labelText: 'First Name',
                                        prefixIcon: Icon(Icons.person_outline, color: AppColors.primary),
                                      ),
                                      validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _lastNameCtrl,
                                      decoration: const InputDecoration(
                                        labelText: 'Last Name',
                                        prefixIcon: Icon(Icons.person_outline, color: AppColors.primary),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _phoneCtrl,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  labelText: 'Phone Number',
                                  prefixIcon: Icon(Icons.phone, color: AppColors.primary),
                                ),
                                validator: (v) => v == null || v.trim().length < 7 ? 'Enter a valid phone number' : null,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: _isSaving ? null : _saveProfile,
                                icon: _isSaving
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                      )
                                    : const Icon(Icons.save, size: 18),
                                label: Text(_isSaving ? 'Saving...' : 'Save Profile', style: const TextStyle(fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),
                      const ListTile(
                        leading: Icon(Icons.public, color: AppColors.primary),
                        title: Text('Service Coverage'),
                        subtitle: Text('United States (Nationwide)'),
                      ),
                      ListTile(
                        leading: Icon(
                          isDriver ? (isApproved ? Icons.verified : Icons.hourglass_top) : Icons.verified_user,
                          color: isDriver ? (isApproved ? Colors.green : Colors.orange) : AppColors.primary,
                        ),
                        title: const Text('Account Status'),
                        subtitle: Text(
                          isDriver
                              ? (isApproved
                                  ? 'Approved Carrier & Driver'
                                  : 'Driver Application Pending Approval (Under Review)')
                              : 'Registered Member',
                        ),
                        trailing: isDriver && !isApproved
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Under Review',
                                  style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 11),
                                ),
                              )
                            : null,
                      ),
                      if (isDriver && !isApproved) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.info_outline, color: Colors.orange, size: 20),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Driver credentials and PDF documents are under review. Carrier dispatch activates upon admin approval.',
                                  style: TextStyle(color: Color(0xFFC05621), fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => Navigator.pushNamed(context, '/driver-profile'),
                            icon: const Icon(Icons.badge, color: AppColors.primary, size: 18),
                            label: const Text('Driver Profile & Documents', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton.icon(
                            onPressed: () => Navigator.pushNamed(context, '/drive'),
                            icon: const Icon(Icons.local_shipping, size: 18),
                            label: const Text('Carrier Load Board', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          AuthService.logout();
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Sign Out', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Footer(),
          ],
        ),
      ),
    );
  }
}
