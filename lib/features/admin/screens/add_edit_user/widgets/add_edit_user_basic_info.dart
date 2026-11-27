import 'package:flutter/material.dart';

/// Basic information text form fields for Add/Edit User screen
class AddEditUserBasicInfo extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController titleController;

  const AddEditUserBasicInfo({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.titleController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: nameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Full Name *',
            hintText: 'e.g. Sara Iqbal',
            prefixIcon: Icon(Icons.badge_outlined),
          ),
          validator: (val) {
            if (val == null || val.trim().isEmpty) {
              return 'Full name is required';
            }
            if (val.trim().length < 2) {
              return 'Name must be at least 2 characters';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email Address *',
            hintText: 'e.g. sara.iqbal@sarachat.com',
            prefixIcon: Icon(Icons.email_outlined),
          ),
          validator: (val) {
            if (val == null || val.trim().isEmpty) {
              return 'Email address is required';
            }
            final emailRegex =
                RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
            if (!emailRegex.hasMatch(val.trim())) {
              return 'Enter a valid email address';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone Number *',
            hintText: '+91 98765 43210',
            prefixIcon: Icon(Icons.phone_outlined),
          ),
          validator: (val) {
            if (val == null || val.trim().isEmpty) {
              return 'Phone number is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: titleController,
          decoration: const InputDecoration(
            labelText: 'Job Title / Designation',
            hintText: 'e.g. Senior Frontend Developer',
            prefixIcon: Icon(Icons.work_outline_rounded),
          ),
        ),
      ],
    );
  }
}
