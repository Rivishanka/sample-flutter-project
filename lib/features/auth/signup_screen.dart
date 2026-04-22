import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_insets.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/custom_app_bar.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import 'auth_controller.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  final _authController = AuthController();
  final _picker = ImagePicker();

  bool _isLoading = false;
  bool _obscure = true;
  String? _gender;
  File? _profileImage;

  static const _genders = ['Male', 'Female', 'Other'];

  @override
  void dispose() {
    _usernameController.dispose();
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1200,
    );
    if (picked == null) return;
    setState(() => _profileImage = File(picked.path));
  }

  Future<void> _onSignup() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final gender = _gender;
    if (gender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a gender')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _authController.signUp(
        username: _usernameController.text,
        password: _passwordController.text,
        name: _nameController.text,
        address: _addressController.text,
        phone: _phoneController.text,
        gender: gender,
        profileImage: _profileImage,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signup successful. Please login.')),
      );
      Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final msg = switch (e.code) {
        'email-already-in-use' => 'This username is already taken.',
        'weak-password' => 'Password is too weak.',
        'invalid-email' => 'Invalid username.',
        _ => 'Signup failed: ${e.message ?? e.code}',
      };
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Signup failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileImage = _profileImage;
    Widget centered(Widget child) {
      return LayoutBuilder(
        builder: (context, constraints) {
          const maxContentWidth = 520.0;
          final width = constraints.maxWidth;
          final contentWidth = width > maxContentWidth ? maxContentWidth : width;
          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(width: contentWidth, child: child),
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Create account'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppInsets.xl),
          child: centered(
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _isLoading ? null : _pickImage,
                        child: CircleAvatar(
                          radius: 34,
                          backgroundColor: AppColors.surface,
                          foregroundImage: profileImage == null
                              ? null
                              : FileImage(profileImage),
                          child: profileImage == null
                              ? const Icon(Icons.camera_alt_outlined)
                              : null,
                        ),
                      ),
                      const SizedBox(width: AppInsets.md),
                      Expanded(
                        child: Text(
                          'Tap to choose a profile picture (optional)',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.mutedText,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppInsets.lg),
                  CustomTextField(
                    controller: _usernameController,
                    label: AppStrings.username,
                    prefixIcon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                    validator: (v) => Validators.requiredField(
                      v,
                      fieldName: AppStrings.username,
                    ),
                  ),
                  const SizedBox(height: AppInsets.md),
                  CustomTextField(
                    controller: _nameController,
                    label: AppStrings.name,
                    prefixIcon: Icons.badge_outlined,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        Validators.requiredField(v, fieldName: AppStrings.name),
                  ),
                  const SizedBox(height: AppInsets.md),
                  CustomTextField(
                    controller: _addressController,
                    label: AppStrings.address,
                    prefixIcon: Icons.location_on_outlined,
                    textInputAction: TextInputAction.next,
                    maxLines: 2,
                    validator: (v) => Validators.requiredField(
                      v,
                      fieldName: AppStrings.address,
                    ),
                  ),
                  const SizedBox(height: AppInsets.md),
                  CustomTextField(
                    controller: _phoneController,
                    label: AppStrings.phone,
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    validator: Validators.phone,
                  ),
                  const SizedBox(height: AppInsets.md),
                  DropdownButtonFormField<String>(
                    initialValue: _gender,
                    items: _genders
                        .map(
                          (g) => DropdownMenuItem(
                            value: g,
                            child: Text(g),
                          ),
                        )
                        .toList(),
                    onChanged: _isLoading ? null : (v) => setState(() => _gender = v),
                    decoration: InputDecoration(
                      labelText: AppStrings.gender,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      prefixIcon: const Icon(Icons.wc_outlined),
                    ),
                    validator: (v) => v == null ? 'Gender is required' : null,
                  ),
                  const SizedBox(height: AppInsets.md),
                  CustomTextField(
                    controller: _passwordController,
                    label: AppStrings.password,
                    prefixIcon: Icons.lock_outline,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    validator: (v) => Validators.minLength(
                      v,
                      6,
                      fieldName: AppStrings.password,
                    ),
                    suffixIcon: _obscure ? Icons.visibility : Icons.visibility_off,
                    onSuffixTap: () => setState(() => _obscure = !_obscure),
                  ),
                  const SizedBox(height: AppInsets.lg),
                  CustomButton(
                    label: AppStrings.signup,
                    icon: Icons.person_add_alt_1,
                    isLoading: _isLoading,
                    onPressed: _onSignup,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

