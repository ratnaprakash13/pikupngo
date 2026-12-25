import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../services/api_config.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  bool _submitted = false;
  bool _isLoading = false;

  Future<void> _submitContact() async {
    setState(() {
      _submitted = true;
    });

    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final response = await http.post(
          Uri.parse('${ApiConfig.baseUrl}/api/auth/contact'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'name': _nameController.text.trim(),
            'email': _emailController.text.trim(),
            'phone': _phoneController.text.trim(),
            'subject': _subjectController.text.trim().isNotEmpty
                ? _subjectController.text.trim()
                : 'New website inquiry',
            'message': _messageController.text.trim(),
          }),
        );

        if (mounted) {
          if (response.statusCode == 200 || response.statusCode == 204) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Your query has been sent successfully!'),
                backgroundColor: AppColors.primary,
              ),
            );
            // Reset form
            _nameController.clear();
            _emailController.clear();
            _phoneController.clear();
            _subjectController.clear();
            _messageController.clear();
            setState(() {
              _submitted = false;
            });
          } else {
            // Fallback to email client
            final Uri mailUri = Uri(
              scheme: 'mailto',
              path: 'pikupngoaz@gmail.com',
              queryParameters: {
                'subject': _subjectController.text.trim().isNotEmpty
                    ? _subjectController.text.trim()
                    : 'New inquiry from Pikup N Go Mobile App',
                'body': 'Name: ${_nameController.text.trim()}\n'
                    'Email: ${_emailController.text.trim()}\n'
                    'Phone: ${_phoneController.text.trim()}\n\n'
                    '${_messageController.text.trim()}',
              },
            );
            if (await canLaunchUrl(mailUri)) {
              await launchUrl(mailUri);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please send email directly to pikupngoaz@gmail.com'),
                  backgroundColor: Colors.orange,
                ),
              );
            }
          }
        }
      } catch (e) {
        if (mounted) {
          // Fallback to email client on connection error
          final Uri mailUri = Uri(
            scheme: 'mailto',
            path: 'pikupngoaz@gmail.com',
            queryParameters: {
              'subject': _subjectController.text.trim().isNotEmpty
                  ? _subjectController.text.trim()
                  : 'New inquiry from Pikup N Go Mobile App',
              'body': 'Name: ${_nameController.text.trim()}\n'
                  'Email: ${_emailController.text.trim()}\n'
                  'Phone: ${_phoneController.text.trim()}\n\n'
                  '${_messageController.text.trim()}',
            },
          );
          if (await canLaunchUrl(mailUri)) {
            await launchUrl(mailUri);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please contact us at pikupngoaz@gmail.com'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(currentRoute: '/contact'),
      endDrawer: const MobileDrawer(currentRoute: '/contact'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: ResponsiveContainer(
                child: Column(
                  children: [
                    // TOP TWO-COLUMN PANEL
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.darkNavy.withOpacity(0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Responsive(
                        mobile: Column(
                          children: [
                            _buildInfoPanel(),
                            _buildFormPanel(),
                          ],
                        ),
                        desktop: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(flex: 5, child: _buildInfoPanel()),
                            Expanded(flex: 7, child: _buildFormPanel()),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    // MAP CARD AT THE BOTTOM
                    _buildMapSection(context),
                  ],
                ),
              ),
            ),
            const Footer(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoPanel() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: const BoxDecoration(
        gradient: AppColors.carrierGradient,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Contact Pikup N Go',
              style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Questions, service inquiries, and business communication in one place',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white, height: 1.25),
          ),
          const SizedBox(height: 16),
          Text(
            'Reach out to us for shipment support, business questions, onboarding help, or general inquiries. We are based in Phoenix, Arizona and building a connected delivery experience for customers and carriers.',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14, height: 1.6),
          ),
          const SizedBox(height: 36),
          const _InfoDetailRow(
            icon: Icons.email,
            label: 'Query Email',
            value: 'pikupngoaz@gmail.com',
          ),
          const SizedBox(height: 20),
          const _InfoDetailRow(
            icon: Icons.send_and_archive,
            label: 'Business Email',
            value: 'shippings@pikupngo.com',
          ),
          const SizedBox(height: 20),
          const _InfoDetailRow(
            icon: Icons.location_on,
            label: 'Address',
            value: '4030 N, 27th Ave, Suite J, Phoenix, AZ, USA',
          ),
          const SizedBox(height: 32),
          Text(
            'Our platform is focused on transactional communication and service coordination, not spam messaging.',
            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12, fontStyle: FontStyle.italic, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildFormPanel() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: Colors.white,
      child: Form(
        key: _formKey,
        autovalidateMode: _submitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SEND A QUERY',
              style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tell us how we can help',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            const SizedBox(height: 12),
            const Text(
              'Fill out the form below to send your message directly to our support team.',
              style: TextStyle(color: AppColors.secondaryText, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 28),
            
            // Row for Name and Email
            Responsive(
              mobile: Column(
                children: [
                  _buildTextField(
                    controller: _nameController,
                    label: 'Full Name',
                    hint: 'Your full name',
                    icon: Icons.person,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Full name is required' : null,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _emailController,
                    label: 'Email',
                    hint: 'you@example.com',
                    icon: Icons.email,
                    validator: (val) => val == null || !val.contains('@') ? 'A valid email is required' : null,
                  ),
                ],
              ),
              desktop: Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _nameController,
                      label: 'Full Name',
                      hint: 'Your full name',
                      icon: Icons.person,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Full name is required' : null,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: _buildTextField(
                      controller: _emailController,
                      label: 'Email',
                      hint: 'you@example.com',
                      icon: Icons.email,
                      validator: (val) => val == null || !val.contains('@') ? 'A valid email is required' : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Row for Phone and Subject
            Responsive(
              mobile: Column(
                children: [
                  _buildTextField(
                    controller: _phoneController,
                    label: 'Phone Number',
                    hint: '+1-000-000-0000',
                    icon: Icons.phone,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _subjectController,
                    label: 'Subject',
                    hint: 'What is this about?',
                    icon: Icons.subject,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Subject is required' : null,
                  ),
                ],
              ),
              desktop: Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _phoneController,
                      label: 'Phone Number',
                      hint: '+1-000-000-0000',
                      icon: Icons.phone,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: _buildTextField(
                      controller: _subjectController,
                      label: 'Subject',
                      hint: 'What is this about?',
                      icon: Icons.subject,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Subject is required' : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Message box
            _buildTextField(
              controller: _messageController,
              label: 'Message',
              hint: 'Write your question, shipment inquiry, or business message here',
              icon: Icons.message,
              maxLines: 6,
              validator: (val) => val == null || val.trim().isEmpty ? 'Message is required' : null,
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitContact,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Send Query', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.darkText)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            alignLabelWithHint: maxLines > 1,
            prefixIcon: maxLines == 1 ? Icon(icon, color: AppColors.primary, size: 20) : null,
            contentPadding: EdgeInsets.all(maxLines > 1 ? 16 : 14),
          ),
        ),
      ],
    );
  }

  Widget _buildMapSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Responsive(
        mobile: Column(
          children: [
            _buildMapInfo(),
            _buildMapPlaceholderCard(),
          ],
        ),
        desktop: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 4, child: _buildMapInfo()),
            Expanded(flex: 8, child: _buildMapPlaceholderCard()),
          ],
        ),
      ),
    );
  }

  Widget _buildMapInfo() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'OUR LOCATION',
            style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
          const SizedBox(height: 8),
          const Text(
            'Find us in Phoenix, Arizona',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.darkText),
          ),
          const SizedBox(height: 16),
          const Text(
            'This map shows the listed business location for Pikup N Go so customers, partners, and reviewers can verify our address.',
            style: TextStyle(color: AppColors.secondaryText, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Icon(Icons.location_on, color: AppColors.primary, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  '4030 N, 27th Ave, Suite J, Phoenix, AZ, USA',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.darkText, height: 1.4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMapPlaceholderCard() {
    return GestureDetector(
      onTap: () {
        launchUrl(
          Uri.parse('https://www.google.com/maps/search/?api=1&query=4030+N+27th+Ave+Suite+J+Phoenix+AZ+USA'),
          mode: LaunchMode.externalApplication,
        );
      },
      child: Container(
        height: 300,
        decoration: BoxDecoration(
          color: AppColors.backgroundLight,
          gradient: const LinearGradient(
            colors: [Color(0xFFEAF4EE), AppColors.primaryLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 4)),
                  ],
                ),
                child: const Icon(Icons.map, color: AppColors.primary, size: 36),
              ),
              const SizedBox(height: 16),
              const Text(
                'Click to Open Google Maps Location',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.darkText),
              ),
              const SizedBox(height: 4),
              const Text(
                '4030 N, 27th Ave, Suite J, Phoenix, AZ, USA',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primaryLight, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }
}
