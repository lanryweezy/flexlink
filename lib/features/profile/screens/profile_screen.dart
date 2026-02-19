import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/profile_menu_item.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: Text(
          'Profile',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.darkGrey,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.go('/ai-chat'),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppTheme.accentGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.chat_bubble_outline,
                color: AppTheme.primaryWhite,
                size: 20,
              ),
            ),
            tooltip: 'AI Assistant',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Profile Header
              _buildProfileHeader(context),
              
              const SizedBox(height: 32),
              
              // Account Section
              _buildSection(
                context,
                'Account',
                [
                  ProfileMenuItem(
                    title: 'Personal Information',
                    subtitle: 'Update your profile details',
                    icon: Icons.person_outline,
                    onTap: () => _showComingSoon(context, 'Personal Information'),
                  ),
                  ProfileMenuItem(
                    title: 'Security Settings',
                    subtitle: 'Password, PIN, and security',
                    icon: Icons.security_outlined,
                    onTap: () => _showComingSoon(context, 'Security Settings'),
                  ),
                  ProfileMenuItem(
                    title: 'Linked Accounts',
                    subtitle: 'Manage your bank connections',
                    icon: Icons.account_balance_outlined,
                    onTap: () => _showComingSoon(context, 'Linked Accounts'),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Financial Section
              _buildSection(
                context,
                'Financial',
                [
                  ProfileMenuItem(
                    title: 'Transaction History',
                    subtitle: 'View all your transactions',
                    icon: Icons.history_outlined,
                    onTap: () => context.go('/ai-chat'),
                  ),
                  ProfileMenuItem(
                    title: 'Payment Methods',
                    subtitle: 'Cards, bank accounts, and wallets',
                    icon: Icons.payment_outlined,
                    onTap: () => _showComingSoon(context, 'Payment Methods'),
                  ),
                  ProfileMenuItem(
                    title: 'Savings Goals',
                    subtitle: 'Track your financial goals',
                    icon: Icons.savings_outlined,
                    onTap: () => _showComingSoon(context, 'Savings Goals'),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Preferences Section
              _buildSection(
                context,
                'Preferences',
                [
                  ProfileMenuItem(
                    title: 'Notifications',
                    subtitle: 'Manage your notifications',
                    icon: Icons.notifications_outlined,
                    onTap: () => _showComingSoon(context, 'Notifications'),
                  ),
                  ProfileMenuItem(
                    title: 'Language',
                    subtitle: 'English, Yoruba, Igbo, Hausa',
                    icon: Icons.language_outlined,
                    onTap: () => _showComingSoon(context, 'Language Settings'),
                  ),
                  ProfileMenuItem(
                    title: 'Theme',
                    subtitle: 'Light, Dark, or Auto',
                    icon: Icons.palette_outlined,
                    onTap: () => _showComingSoon(context, 'Theme Settings'),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Support Section
              _buildSection(
                context,
                'Support',
                [
                  ProfileMenuItem(
                    title: 'Help & FAQ',
                    subtitle: 'Get help and find answers',
                    icon: Icons.help_outline,
                    onTap: () => context.go('/ai-chat'),
                  ),
                  ProfileMenuItem(
                    title: 'Contact Support',
                    subtitle: 'Reach out to our team',
                    icon: Icons.support_agent_outlined,
                    onTap: () => context.go('/ai-chat'),
                  ),
                  ProfileMenuItem(
                    title: 'About Flexlink',
                    subtitle: 'Version 1.0.0',
                    icon: Icons.info_outline,
                    onTap: () => _showAboutDialog(context),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              
              // Logout Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _showLogoutDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.errorRed,
                    foregroundColor: AppTheme.primaryWhite,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Logout',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;
        
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryGreen.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              // Profile Picture
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.primaryWhite.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(
                    color: AppTheme.primaryWhite.withOpacity(0.3),
                    width: 3,
                  ),
                ),
                child: Icon(
                  Icons.person,
                  color: AppTheme.primaryWhite,
                  size: 40,
                ),
              ),
              
              const SizedBox(height: 16),
              
              // User Name
              Text(
                user?.fullName ?? 'User Name',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppTheme.primaryWhite,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 4),
              
              // User Email
              Text(
                user?.email ?? 'user@example.com',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.primaryWhite.withOpacity(0.9),
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              // Edit Profile Button
              OutlinedButton(
                onPressed: () => _showComingSoon(context, 'Edit Profile'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryWhite,
                  side: BorderSide(color: AppTheme.primaryWhite.withOpacity(0.5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text('Edit Profile'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.darkGrey,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.primaryWhite,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Coming Soon',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.darkGrey,
          ),
        ),
        content: Text(
          '$feature will be available soon. For now, you can use our AI chat to access this feature.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.mediumGrey,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppTheme.mediumGrey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/ai-chat');
            },
            child: const Text('Go to AI Chat'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Flexlink',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.account_balance_wallet,
          color: AppTheme.primaryWhite,
          size: 30,
        ),
      ),
      children: [
        const SizedBox(height: 16),
        Text(
          'Flexlink is a Nigerian fintech app that provides seamless financial services through AI-powered conversations.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.mediumGrey,
          ),
        ),
      ],
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Logout',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.darkGrey,
          ),
        ),
        content: Text(
          'Are you sure you want to logout? You will need to sign in again to access your account.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.mediumGrey,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppTheme.mediumGrey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorRed,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
} 