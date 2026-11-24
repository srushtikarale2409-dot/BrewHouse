import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    final user = context.read<ProfileProvider>().currentUser;

    _nameController = TextEditingController(
      text: user?.name ?? '',
    );

    _emailController = TextEditingController(
      text: user?.email ?? '',
    );

    _phoneController = TextEditingController(
      text: user?.phone ?? '',
    );

    _addressController = TextEditingController(
      text: user?.address ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();

    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _saving = true;
    });

    final success =
        await context.read<ProfileProvider>().updateProfile(
              name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              phone: _phoneController.text.trim(),
              address: _addressController.text.trim(),
            );

    if (!mounted) {
      return;
    }

    setState(() {
      _saving = false;
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
        ),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile update failed'),
        ),
      );
    }
  }

  InputDecoration _decoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: Color(0xFF8A7466),
      ),
      prefixIcon: Icon(
        icon,
        color: const Color(0xFF8A7466),
        size: 20,
      ),
      filled: true,
      fillColor: const Color(0xFF2A211C),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFF3A2E27),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE0704A),
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1512),

      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1512),
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Color(0xFFF5EBE3),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            color: Color(0xFFF5EBE3),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                // Profile Icon
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    margin: const EdgeInsets.only(
                      bottom: 24,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE0704A),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Color(0xFF1C1512),
                      size: 32,
                    ),
                  ),
                ),

                // Name
                TextFormField(
                  controller: _nameController,
                  style: const TextStyle(
                    color: Color(0xFFF5EBE3),
                  ),
                  textInputAction: TextInputAction.next,
                  decoration: _decoration(
                    'Name',
                    Icons.person_outline,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Enter your name';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 14),

                // Email
                TextFormField(
                  controller: _emailController,
                  style: const TextStyle(
                    color: Color(0xFFF5EBE3),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: _decoration(
                    'Email',
                    Icons.email_outlined,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Enter your email';
                    }

                    final email = v.trim();

                    final ok = RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    ).hasMatch(email);

                    if (!ok) {
                      return 'Enter a valid email';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 14),

                // Phone
                TextFormField(
                  controller: _phoneController,
                  style: const TextStyle(
                    color: Color(0xFFF5EBE3),
                  ),
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: _decoration(
                    'Phone',
                    Icons.phone_outlined,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Enter your phone number';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 14),

                // Address
                TextFormField(
                  controller: _addressController,
                  style: const TextStyle(
                    color: Color(0xFFF5EBE3),
                  ),
                  maxLines: 2,
                  textInputAction: TextInputAction.done,
                  decoration: _decoration(
                    'Delivery address',
                    Icons.location_on_outlined,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Enter a delivery address';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 28),

                // Save Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE0704A),
                    disabledBackgroundColor:
                        const Color(0xFF8A7466),
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  onPressed: _saving ? null : _save,

                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(
                              Color(0xFF1C1512),
                            ),
                          ),
                        )
                      : const Text(
                          'Save',
                          style: TextStyle(
                            color: Color(0xFF1C1512),
                            fontWeight: FontWeight.w600,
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
}