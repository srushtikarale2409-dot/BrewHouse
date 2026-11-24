import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Login Controllers
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();

  // Register Controllers
  final _regNameController = TextEditingController();
  final _regEmailController = TextEditingController();
  final _regPasswordController = TextEditingController();
  final _regPhoneController = TextEditingController();
  final _regAddressController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _regNameController.dispose();
    _regEmailController.dispose();
    _regPasswordController.dispose();
    _regPhoneController.dispose();
    _regAddressController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _loginEmailController.text.trim();
    final password = _loginPasswordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in both Email and Password')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final success = await context.read<ProfileProvider>().login(email, password);
    setState(() => _isLoading = false);

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logged in successfully!')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid Email or Password')),
      );
    }
  }

  Future<void> _handleRegister() async {
    final name = _regNameController.text.trim();
    final email = _regEmailController.text.trim();
    final password = _regPasswordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in Name, Email, and Password')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final success = await context.read<ProfileProvider>().signup(
          name,
          email,
          password,
          _regPhoneController.text.trim(),
          _regAddressController.text.trim(),
        );
    setState(() => _isLoading = false);

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Account for $name created successfully!')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registration failed. Email may already exist.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1512),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1512),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFF5EBE3)),
        title: const Text('Account Authentication',
            style: TextStyle(color: Color(0xFFF5EBE3), fontWeight: FontWeight.w600)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFE0704A),
          labelColor: const Color(0xFFE0704A),
          unselectedLabelColor: const Color(0xFF8A7466),
          tabs: const [
            Tab(text: 'Sign In'),
            Tab(text: 'Register'),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabController,
          children: [
            // Login Form
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: ListView(
                children: [
                  const SizedBox(height: 20),
                  const Icon(Icons.local_cafe, size: 60, color: Color(0xFFE0704A)),
                  const SizedBox(height: 16),
                  const Center(
                    child: Text('Welcome Back to Brew House',
                        style: TextStyle(
                            color: Color(0xFFF5EBE3),
                            fontSize: 18,
                            fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 30),
                  _buildInput(_loginEmailController, 'Email', Icons.email),
                  const SizedBox(height: 14),
                  _buildInput(_loginPasswordController, 'Password', Icons.lock,
                      obscureText: true),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE0704A),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _isLoading ? null : _handleLogin,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Color(0xFF1C1512))
                        : const Text('Sign In',
                            style: TextStyle(
                                color: Color(0xFF1C1512),
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                  ),
                ],
              ),
            ),
            // Register Form
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: ListView(
                children: [
                  const SizedBox(height: 10),
                  const Center(
                    child: Text('Create a new Brew House Profile',
                        style: TextStyle(
                            color: Color(0xFFF5EBE3),
                            fontSize: 18,
                            fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 20),
                  _buildInput(_regNameController, 'Full Name', Icons.person),
                  const SizedBox(height: 14),
                  _buildInput(_regEmailController, 'Email Address', Icons.email),
                  const SizedBox(height: 14),
                  _buildInput(_regPasswordController, 'Password', Icons.lock,
                      obscureText: true),
                  const SizedBox(height: 14),
                  _buildInput(_regPhoneController, 'Phone Number (Optional)', Icons.phone),
                  const SizedBox(height: 14),
                  _buildInput(_regAddressController, 'Delivery Address (Optional)',
                      Icons.location_on),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE0704A),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _isLoading ? null : _handleRegister,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Color(0xFF1C1512))
                        : const Text('Create Profile & Save to DB',
                            style: TextStyle(
                                color: Color(0xFF1C1512),
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController controller, String label, IconData icon,
      {bool obscureText = false}) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: const TextStyle(color: Color(0xFFF5EBE3)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF8A7466)),
        prefixIcon: Icon(icon, color: const Color(0xFFE0704A)),
        filled: true,
        fillColor: const Color(0xFF2A211C),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
