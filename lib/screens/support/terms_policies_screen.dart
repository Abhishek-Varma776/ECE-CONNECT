import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


class TermsPoliciesScreen extends StatefulWidget {
  const TermsPoliciesScreen({super.key});

  @override
  State<TermsPoliciesScreen> createState() => _TermsPoliciesScreenState();
}

class _TermsPoliciesScreenState extends State<TermsPoliciesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms & Policies'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Terms of Service'),
            Tab(text: 'Privacy Policy'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTermsOfService(),
          _buildPrivacyPolicy(),
        ],
      ),
    );
  }

  Widget _buildTermsOfService() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Terms of Service',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildSection(
            '1. Acceptance of Terms',
            'By accessing and using the VGNT ECE Connect app, you accept and agree to be bound by the terms and provision of this agreement.',
          ),
          _buildSection(
            '2. Use License',
            'Permission is granted to temporarily download one copy of the app for personal, non-commercial transitory viewing only.',
          ),
          _buildSection(
            '3. User Account',
            'You are responsible for maintaining the confidentiality of your account and password. You agree to accept responsibility for all activities that occur under your account.',
          ),
          _buildSection(
            '4. User Conduct',
            'You agree not to use the app to:\n• Post false or misleading information\n• Harass or bully other users\n• Share inappropriate content\n• Violate any applicable laws',
          ),
          _buildSection(
            '5. Content',
            'Users are responsible for the content they post. We reserve the right to remove content that violates our terms.',
          ),
          _buildSection(
            '6. Termination',
            'We may terminate or suspend your account immediately, without prior notice, for any reason.',
          ),
          _buildSection(
            '7. Changes to Terms',
            'We reserve the right to modify these terms at any time. Continued use of the app constitutes acceptance of the modified terms.',
          ),
          _buildSection(
            '8. Contact Information',
            'If you have any questions about these Terms of Service, please contact us at support@vgntece.edu.',
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyPolicy() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Privacy Policy',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildSection(
            '1. Information We Collect',
            'We collect information you provide directly to us, such as when you create an account, post content, or contact us.',
          ),
          _buildSection(
            '2. How We Use Your Information',
            'We use the information we collect to:\n• Provide and maintain the app\n• Process your requests\n• Send you notifications\n• Improve our services',
          ),
          _buildSection(
            '3. Information Sharing',
            'We do not sell, trade, or otherwise transfer your personal information to third parties without your consent.',
          ),
          _buildSection(
            '4. Data Security',
            'We implement appropriate security measures to protect your personal information against unauthorized access.',
          ),
          _buildSection(
            '5. Cookies and Tracking',
            'We may use cookies and similar technologies to enhance your experience and analyze app usage.',
          ),
          _buildSection(
            '6. Third-Party Services',
            'Our app may contain links to third-party services. We are not responsible for their privacy practices.',
          ),
          _buildSection(
            '7. Children\'s Privacy',
            'Our app is not intended for children under 13. We do not knowingly collect personal information from children under 13.',
          ),
          _buildSection(
            '8. Your Rights',
            'You have the right to:\n• Access your personal information\n• Correct inaccurate information\n• Request deletion of your data\n• Opt out of communications',
          ),
          _buildSection(
            '9. Changes to Privacy Policy',
            'We may update this privacy policy from time to time. We will notify you of any changes by posting the new policy.',
          ),
          _buildSection(
            '10. Contact Us',
            'If you have questions about this Privacy Policy, please contact us at privacy@vgntece.edu.',
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
} 