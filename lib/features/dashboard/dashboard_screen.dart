import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_insets.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/custom_app_bar.dart';
import '../../models/user_model.dart';
import '../../routes/app_routes.dart';
import '../auth/auth_controller.dart';
import 'bottom_nav.dart';
import 'drawer_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _authController = AuthController();

  int _index = 0;
  bool _loadingProfile = true;
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _loadingProfile = true);
    try {
      final user = await _authController.currentUserProfile();
      if (!mounted) return;
      setState(() => _user = user);
    } catch (_) {
      // Keep dashboard usable even if profile can't be loaded.
    } finally {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  Future<void> _logout() async {
    try {
      await _authController.logout();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _PlaceholderPage(
        title: AppStrings.home,
        subtitle: 'Home content goes here.',
      ),
      _PlaceholderPage(
        title: AppStrings.notifications,
        subtitle: 'Notifications content goes here.',
      ),
      _PlaceholderPage(
        title: AppStrings.profile,
        subtitle: _user == null ? 'Profile not loaded.' : 'Hello, ${_user!.name}',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Dashboard'),
      drawer: DrawerWidget(
        user: _user,
        onHome: () => setState(() => _index = 0),
        onSettings: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Settings (placeholder)')),
          );
        },
        onAbout: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('About (placeholder)')),
          );
        },
        onLogout: _logout,
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: _index,
        onChanged: (i) => setState(() => _index = i),
      ),
      body: _loadingProfile
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(AppInsets.xl),
              child: pages[_index],
            ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppInsets.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: AppInsets.sm),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedText,
                ),
          ),
        ],
      ),
    );
  }
}

