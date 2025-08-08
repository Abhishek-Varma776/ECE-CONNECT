import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


class FAQsScreen extends StatefulWidget {
  const FAQsScreen({super.key});

  @override
  State<FAQsScreen> createState() => _FAQsScreenState();
}

class _FAQsScreenState extends State<FAQsScreen> {
  final List<FAQItem> _faqs = [
    FAQItem(
      question: 'How do I create an account?',
      answer: 'You can create an account by clicking on the "Sign Up" button on the login screen. You\'ll need to provide your email, password, and basic information.',
    ),
    FAQItem(
      question: 'How do I post a job as an alumni?',
      answer: 'As an alumni, you can post jobs by clicking the "Post Job" button on the home screen. You\'ll need to fill in the job details including title, company, description, and requirements.',
    ),
    FAQItem(
      question: 'How do I apply for a job?',
      answer: 'To apply for a job, click on the job card to view details, then click the "Apply" button. You\'ll need to provide your resume and cover letter.',
    ),
    FAQItem(
      question: 'How do I chat with other users?',
      answer: 'You can start a chat by going to a user\'s profile and clicking the "Message" button. You can also access your chats from the chat section.',
    ),
    FAQItem(
      question: 'How do I update my profile?',
      answer: 'Go to your profile section and click the edit button. You can update your personal information, profile picture, and other details.',
    ),
    FAQItem(
      question: 'How do I report inappropriate content?',
      answer: 'If you find inappropriate content, you can report it by clicking the three dots menu on the content and selecting "Report". Our team will review it promptly.',
    ),
    FAQItem(
      question: 'How do I change my notification settings?',
      answer: 'Go to Settings in the app menu, then select "Notification Settings" to customize which notifications you want to receive.',
    ),
    FAQItem(
      question: 'How do I reset my password?',
      answer: 'On the login screen, click "Forgot Password" and enter your email address. You\'ll receive a password reset link via email.',
    ),
    FAQItem(
      question: 'How do I delete my account?',
      answer: 'To delete your account, go to Settings > Privacy > Delete Account. Please note that this action cannot be undone.',
    ),
    FAQItem(
      question: 'How do I contact support?',
      answer: 'You can contact support by going to Settings > Help & Support > Contact Support. You can reach us via email, phone, or WhatsApp.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Frequently Asked Questions'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _faqs.length,
        itemBuilder: (context, index) {
          return _buildFAQItem(_faqs[index]);
        },
      ),
    );
  }

  Widget _buildFAQItem(FAQItem faq) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: ExpansionTile(
        title: Text(
          faq.question,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              faq.answer,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FAQItem {
  final String question;
  final String answer;

  FAQItem({
    required this.question,
    required this.answer,
  });
} 