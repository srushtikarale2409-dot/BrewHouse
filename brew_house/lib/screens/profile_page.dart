import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../providers/cart_provider.dart';
import '../providers/favourites_provider.dart';
import '../providers/order_provider.dart';
import '../providers/profile_provider.dart';
import 'auth_page.dart';
import '../services/token_store.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  // NEW: call this right after switching to a different (now-active) account,
  // so every other provider drops the previous user's data and reloads its own.
  Future<void> _refreshAllForActiveAccount(BuildContext context) async {
    await Future.wait([
      context.read<OrderProvider>().loadFromDb(),
      context.read<CartProvider>().loadFromDb(),
      context.read<FavoritesProvider>().loadFromDb(),
    ]);
  }

  void _showSwitchProfileModal(BuildContext context) {
    final profileProvider = context.read<ProfileProvider>();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1512),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final allUsers = profileProvider.allUsers;
            final currentUser = profileProvider.currentUser;

            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select Profile',
                        style: TextStyle(
                          color: Color(0xFFF5EBE3),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.add, color: Color(0xFFE0704A)),
                        label: const Text('Add Profile',
                            style: TextStyle(color: Color(0xFFE0704A))),
                        onPressed: () {
                          Navigator.pop(context);
                          _showAddProfileDialog(context);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (allUsers.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'No profiles found. Add a profile below!',
                        style: TextStyle(color: Color(0xFF8A7466)),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: allUsers.length,
                        itemBuilder: (context, index) {
                          final user = allUsers[index];
                          final isSelected = currentUser?.id == user.id;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFE0704A).withOpacity(0.15)
                                  : const Color(0xFF2A211C),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFE0704A)
                                    : Colors.transparent,
                              ),
                            ),
                            // NEW: Material wrapper fixes the
                            // "ListTile background color or ink splashes
                            // may be invisible" warning — ListTile needs a
                            // Material ancestor to render its ink/background
                            // correctly, which this Container alone doesn't provide.
                            child: Material(
                              type: MaterialType.transparency,
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isSelected
                                      ? const Color(0xFFE0704A)
                                      : const Color(0xFF3A2E27),
                                  child: Text(
                                    user.name.isNotEmpty
                                        ? user.name[0].toUpperCase()
                                        : 'U',
                                    style: TextStyle(
                                      color: isSelected
                                          ? const Color(0xFF1C1512)
                                          : const Color(0xFFF5EBE3),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  user.name,
                                  style: const TextStyle(
                                      color: Color(0xFFF5EBE3),
                                      fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  user.email,
                                  style: const TextStyle(
                                      color: Color(0xFF8A7466), fontSize: 12),
                                ),
                                trailing: isSelected
                                    ? const Icon(Icons.check_circle,
                                        color: Color(0xFFE0704A))
                                    : null,
                                onTap: () {
                                  Navigator.pop(context);
                                  _showPasswordDialog(context, user);
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showPasswordDialog(BuildContext context, User user) {
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2A211C),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'login as ${user.name}',
            style: const TextStyle(
              color: Color(0xFFF5EBE3),
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
          content: _buildTextField(passwordController, 'Password', Icons.lock,
              obscureText: true),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Color(0xFFF5EBE3))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE0704A)),
              onPressed: () async {
                final password = passwordController.text.trim();
                if (password.isEmpty) return;

                final success =
                    await context.read<ProfileProvider>().login(user.email, password);

                // NEW: only after a successful login, reload orders/cart/favorites
                // so they reflect the account that's now active.
                if (success && context.mounted) {
                  await _refreshAllForActiveAccount(context);
                }

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success
                          ? 'Logged in as ${user.name}'
                          : 'Incorrect password'),
                    ),
                  );
                }
              },
              child: const Text('Login', style: TextStyle(color: Color(0xFFF5EBE3))),
            )
          ],
        );
      },
    );
  }

  void _showAddProfileDialog(BuildContext context) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2A211C),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Add New Profile',
              style: TextStyle(color: Color(0xFFF5EBE3))),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextField(nameController, 'Full Name', Icons.person),
                const SizedBox(height: 10),
                _buildTextField(emailController, 'Email', Icons.email),
                const SizedBox(height: 10),
                _buildTextField(passwordController, 'Password', Icons.lock,
                    obscureText: true),
                const SizedBox(height: 10),
                _buildTextField(phoneController, 'Phone (Optional)', Icons.phone),
                const SizedBox(height: 10),
                _buildTextField(
                    addressController, 'Address (Optional)', Icons.location_on),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel',
                  style: TextStyle(color: Color(0xFF8A7466))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE0704A),
              ),
              onPressed: () async {
                final name = nameController.text.trim();
                final email = emailController.text.trim();
                final password = passwordController.text.trim();

                if (name.isEmpty || email.isEmpty || password.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please enter Name, Email, and Password')),
                  );
                  return;
                }

                final success = await context.read<ProfileProvider>().signup(
                      name,
                      email,
                      password,
                      phoneController.text.trim(),
                      addressController.text.trim(),
                    );

                // NEW: a fresh signup logs you in as a brand-new account with
                // zero orders/cart/favorites — make sure the UI reflects that
                // instead of still showing the previous user's data.
                if (success && context.mounted) {
                  await _refreshAllForActiveAccount(context);
                }

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success
                          ? 'Profile for $name created!'
                          : 'Failed to create profile'),
                    ),
                  );
                }
              },
              child: const Text('Save', style: TextStyle(color: Color(0xFF1C1512))),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon,
      {bool obscureText = false}) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: const TextStyle(color: Color(0xFFF5EBE3)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF8A7466)),
        prefixIcon: Icon(icon, color: const Color(0xFFE0704A), size: 20),
        filled: true,
        fillColor: const Color(0xFF1C1512),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>().orders;
    final profileProvider = context.watch<ProfileProvider>();
    final currentUser = profileProvider.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF1C1512),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1512),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFF5EBE3)),
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Color(0xFFF5EBE3),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.switch_account, color: Color(0xFFE0704A)),
            tooltip: 'Switch Profile',
            onPressed: () => _showSwitchProfileModal(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF2A211C),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE0704A),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          currentUser != null && currentUser.name.isNotEmpty
                              ? currentUser.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: Color(0xFF1C1512),
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentUser?.name ?? 'No active profile',
                            style: const TextStyle(
                              color: Color(0xFFF5EBE3),
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            currentUser?.email ?? 'Tap Switch Profile to select or add one',
                            style: const TextStyle(
                              color: Color(0xFF8A7466),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.swap_horiz,
                            size: 18, color: Color(0xFFE0704A)),
                        label: const Text('Switch Profile',
                            style: TextStyle(color: Color(0xFFE0704A))),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE0704A)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () => _showSwitchProfileModal(context),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.person_add,
                            size: 18, color: Color(0xFF1C1512)),
                        label: const Text('Add Profile',
                            style: TextStyle(color: Color(0xFF1C1512))),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE0704A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () => _showAddProfileDialog(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Order History',
            style: TextStyle(
              color: Color(0xFFF5EBE3),
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 12),
          if (orders.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: Color(0xFF2A211C),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.receipt_long_outlined,
                        color: Color(0xFF8A7466),
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'No orders yet',
                      style: TextStyle(
                        color: Color(0xFFF5EBE3),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Your past orders will show up here',
                      style: TextStyle(color: Color(0xFF8A7466), fontSize: 12),
                    ),
                  ],
                ),
              ),
            )
          else
            ...orders.map((order) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A211C),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Order #${order.id.substring(order.id.length - 6)}',
                              style: const TextStyle(
                                color: Color(0xFFF5EBE3),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              order.total.toStringAsFixed(2),
                              style: const TextStyle(
                                color: Color(0xFFE0704A),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${order.itemCount} item${order.itemCount == 1 ? '' : 's'} · '
                          '${order.paymentMethod} · '
                          '${_formatDate(order.placedAt)}',
                          style: const TextStyle(
                            color: Color(0xFF8A7466),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          order.items
                              .map((i) => '${i.quantity}x ${i.name}')
                              .join(', '),
                          style: const TextStyle(
                            color: Color(0xFFB99A85),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '${date.day}/${date.month}/${date.year} $h:$m';
  }
}