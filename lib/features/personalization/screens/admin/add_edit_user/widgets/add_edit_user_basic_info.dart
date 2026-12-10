import 'package:flutter/material.dart';

/// Basic information text form fields for Add/Edit User screen
class AddEditUserBasicInfo extends StatefulWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController? passwordController;
  final TextEditingController phoneController;
  final TextEditingController titleController;
  final bool isEditing;

  const AddEditUserBasicInfo({
    super.key,
    required this.nameController,
    required this.emailController,
    this.passwordController,
    required this.phoneController,
    required this.titleController,
    this.isEditing = false,
  });

  @override
  State<AddEditUserBasicInfo> createState() => _AddEditUserBasicInfoState();
}

class _AddEditUserBasicInfoState extends State<AddEditUserBasicInfo> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: widget.nameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Full Name *',
            hintText: 'e.g. Marcus Vance',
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
          controller: widget.emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email Address *',
            hintText: 'e.g. marcus@example.com',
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
        if (!widget.isEditing && widget.passwordController != null) ...[
          const SizedBox(height: 14),
          TextFormField(
            controller: widget.passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password *',
              hintText: 'e.g. SecurePass123!',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
            ),
            validator: (val) {
              if (val == null || val.isEmpty) {
                return 'Password is required';
              }
              if (val.length < 8) {
                return 'Password must be at least 8 characters';
              }
              return null;
            },
          ),
        ],
        const SizedBox(height: 14),
        TextFormField(
          controller: widget.titleController,
          decoration: const InputDecoration(
            labelText: 'Job Title / Designation',
            hintText: 'e.g. Backend Engineer',
            prefixIcon: Icon(Icons.work_outline_rounded),
          ),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: widget.phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone Number',
            hintText: '+91 98765 43210',
            prefixIcon: Icon(Icons.phone_outlined),
          ),
        ),
      ],
    );
  }
}
