import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/navbar.dart';
import '../../widgets/footer.dart';
import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String _accountType = 'customer'; // customer or driver
  bool _obscurePassword = true;
  bool _acceptedTerms = false;
  bool _isLoading = false;

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Terms, Conditions & Privacy Policy', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content: const SingleChildScrollView(
          child: Text(
            'By creating a Pikup N Go account, you agree to our Terms of Service and Privacy Policy.\n\n'
            '• Shippers must provide accurate item dimensions, weights, and pickup/delivery addresses.\n'
            '• Carriers and drivers must maintain valid driver licensing, registration, and commercial insurance.\n'
            '• Payments are held in escrow and released after delivery handover verification.\n'
            '• Your contact and shipment details are used solely to facilitate delivery matching and support.',
            style: TextStyle(fontSize: 13, height: 1.5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _acceptedTerms = true);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.authPurple),
            child: const Text('Accept Terms & Privacy'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(currentRoute: '/register'),
      endDrawer: const MobileDrawer(currentRoute: '/register'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 700),
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/auth-bg.jpg'),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Color.fromRGBO(0, 0, 0, 0.6),
                    BlendMode.darken,
                  ),
                ),
              ),
              child: Center(
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 480),
                    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                    padding: const EdgeInsets.all(36),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'CREATE AN ACCOUNT',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.authPurple,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Join Pikup N Go to request deliveries or offer carrier services',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                        ),
                        const SizedBox(height: 24),

                        // ACCOUNT TYPE TOGGLE
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: const Center(child: Text('Customer')),
                                selected: _accountType == 'customer',
                                selectedColor: AppColors.primaryLight,
                                onSelected: (selected) {
                                  if (selected) setState(() => _accountType = 'customer');
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ChoiceChip(
                                label: const Center(child: Text('Driver / Carrier')),
                                selected: _accountType == 'driver',
                                selectedColor: AppColors.primaryLight,
                                onSelected: (selected) {
                                  if (selected) setState(() => _accountType = 'driver');
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Full Name / Company Name',
                            prefixIcon: Icon(Icons.person_outline, color: AppColors.authPurple),
                          ),
                          validator: (val) => val == null || val.isEmpty ? 'Please enter your name' : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: Icon(Icons.email_outlined, color: AppColors.authPurple),
                          ),
                          validator: (val) => val == null || !val.contains('@') ? 'Enter a valid email' : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Phone Number',
                            prefixIcon: Icon(Icons.phone_outlined, color: AppColors.authPurple),
                          ),
                          validator: (val) => val == null || val.length < 10 ? 'Enter valid phone number' : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline, color: AppColors.authPurple),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                color: AppColors.secondaryText,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          validator: (val) => val == null || val.length < 6 ? 'Min 6 characters' : null,
                        ),
                        const SizedBox(height: 16),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Checkbox(
                              value: _acceptedTerms,
                              activeColor: AppColors.authPurple,
                              onChanged: (val) => setState(() => _acceptedTerms = val ?? false),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: _showTermsDialog,
                                child: RichText(
                                  text: const TextSpan(
                                    style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                                    children: [
                                      TextSpan(text: 'I agree to the '),
                                      TextSpan(
                                        text: 'Terms, Conditions & Privacy Policy',
                                        style: TextStyle(
                                          color: AppColors.authPurple,
                                          fontWeight: FontWeight.bold,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        ElevatedButton(
                          onPressed: _isLoading
                              ? null
                              : () async {
                                  if (!_acceptedTerms) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Please accept the Terms, Conditions & Privacy Policy.'),
                                        backgroundColor: Colors.orange,
                                      ),
                                    );
                                    return;
                                  }
                                  if (_formKey.currentState!.validate()) {
                                    setState(() => _isLoading = true);
                                    String firstName = _nameController.text.trim();
                                    String lastName = '';
                                    final parts = _nameController.text.trim().split(' ');
                                    if (parts.length > 1) {
                                      firstName = parts.first;
                                      lastName = parts.sublist(1).join(' ');
                                    }

                                    final regError = await AuthService.register(
                                      email: _emailController.text.trim(),
                                      password: _passwordController.text,
                                      firstName: firstName,
                                      lastName: lastName,
                                      phone: _phoneController.text.trim(),
                                      isShipper: _accountType == 'customer',
                                      isDriver: _accountType == 'driver',
                                    );

                                    if (mounted) {
                                      if (regError == null) {
                                        final loginSuccess = await AuthService.login(
                                          _emailController.text.trim(),
                                          _passwordController.text,
                                        );
                                        if (mounted) {
                                          setState(() => _isLoading = false);
                                          if (loginSuccess) {
                                            Navigator.pushReplacementNamed(context, '/history');
                                          } else {
                                            Navigator.pushReplacementNamed(context, '/login');
                                          }
                                        }
                                      } else {
                                        setState(() => _isLoading = false);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Registration failed: $regError'),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.authPurple,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Text('Create Account', style: TextStyle(fontSize: 16)),
                        ),
                        const SizedBox(height: 24),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Already have an account? ", style: TextStyle(color: AppColors.secondaryText)),
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(context, '/login'),
                              child: const Text(
                                'Sign In',
                                style: TextStyle(color: AppColors.authPurple, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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
