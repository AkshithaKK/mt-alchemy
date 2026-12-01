import 'package:flutter/material.dart';

import '../../models/learning.dart';
import '../../services/firestore_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'site_widgets.dart';

// -------------------- CONTACT PAGE --------------------

class ContactPage extends StatefulWidget {
  /// Enquiry type to pre-select, e.g. when arriving from a service's
  /// Enquire button.
  final String? initialType;

  const ContactPage({super.key, this.initialType});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final organizationController = TextEditingController();
  final messageController = TextEditingController();
  late String enquiryType = enquiryTypes.contains(widget.initialType)
      ? widget.initialType!
      : enquiryTypes.first;
  bool sending = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    organizationController.dispose();
    messageController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => sending = true);
    try {
      await Db.addEnquiry(Enquiry(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        organization: organizationController.text.trim(),
        type: enquiryType,
        message: messageController.text.trim(),
      ));
      if (!mounted) return;
      formKey.currentState!.reset();
      for (final c in [
        nameController,
        emailController,
        phoneController,
        organizationController,
        messageController,
      ]) {
        c.clear();
      }
      showSnack(context,
          'Thank you! Your enquiry was received. Our team will contact you within 2 working days.');
    } catch (e) {
      if (mounted) showSnack(context, 'Sorry, the enquiry could not be sent: $e');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const PageBanner(
            image: 'assets/images/service_corporate.jpg',
            title: "Let's build a thriving workplace together.",
            subtitle:
            'Tell us about your coaching, training or partnership needs and we will get back to you.',
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 650),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE8E2D5)),
              ),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Send us an enquiry',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 22),
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Please enter your name'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email address',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        if (value == null ||
                            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(value.trim())) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone (optional)',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: organizationController,
                      decoration: const InputDecoration(
                        labelText: 'Organization (optional)',
                        prefixIcon: Icon(Icons.business_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: enquiryType,
                      decoration: const InputDecoration(
                        labelText: 'Enquiry type',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: [
                        for (final t in enquiryTypes)
                          DropdownMenuItem(value: t, child: Text(t)),
                      ],
                      onChanged: (v) => setState(() => enquiryType = v ?? enquiryType),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: messageController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'How can we help?',
                        alignLabelWithHint: true,
                      ),
                      validator: (value) =>
                      value == null || value.trim().length < 10
                          ? 'Please enter at least 10 characters'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: navy,
                        padding: const EdgeInsets.all(18),
                      ),
                      onPressed: sending ? null : submit,
                      child: Text(sending ? 'Sending…' : 'Submit Enquiry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}
