import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/biller_service_card.dart';

class BillersScreen extends StatelessWidget {
  const BillersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: Text(
          'Bill Payments',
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // AI Chat Promotion
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accentGreen.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.smart_toy,
                      color: AppTheme.primaryWhite,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Use AI Chat for Seamless Payments',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.primaryWhite,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Get personalized assistance and complete all transactions through natural conversation',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.primaryWhite.withOpacity(0.9),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/ai-chat'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryWhite,
                        foregroundColor: AppTheme.primaryGreen,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'Start AI Chat',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              Text(
                'Available Services',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGrey,
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Biller Services Grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  BillerServiceCard(
                    title: 'Airtime',
                    subtitle: 'Recharge your phone',
                    icon: Icons.phone_android,
                    color: AppTheme.primaryGreen,
                    onTap: () => _showAIChatPrompt(context, 'airtime'),
                  ),
                  BillerServiceCard(
                    title: 'Data',
                    subtitle: 'Buy internet bundle',
                    icon: Icons.wifi,
                    color: AppTheme.infoBlue,
                    onTap: () => _showAIChatPrompt(context, 'data'),
                  ),
                  BillerServiceCard(
                    title: 'Electricity',
                    subtitle: 'Pay utility bills',
                    icon: Icons.electric_bolt,
                    color: AppTheme.warningOrange,
                    onTap: () => _showAIChatPrompt(context, 'electricity'),
                  ),
                  BillerServiceCard(
                    title: 'Cable TV',
                    subtitle: 'Pay subscription',
                    icon: Icons.tv,
                    color: AppTheme.primaryRed,
                    onTap: () => _showAIChatPrompt(context, 'cable'),
                  ),
                  BillerServiceCard(
                    title: 'Education',
                    subtitle: 'Pay school fees',
                    icon: Icons.school,
                    color: AppTheme.accentGreen,
                    onTap: () => _showAIChatPrompt(context, 'education'),
                  ),
                  BillerServiceCard(
                    title: 'Insurance',
                    subtitle: 'Pay premiums',
                    icon: Icons.security,
                    color: AppTheme.mediumGrey,
                    onTap: () => _showAIChatPrompt(context, 'insurance'),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              
              // Transaction History Section
              Container(
                padding: const EdgeInsets.all(20),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Transactions',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGrey,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/ai-chat'),
                          child: Text(
                            'View All',
                            style: TextStyle(
                              color: AppTheme.primaryGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTransactionItem(
                      context,
                      'Airtime Purchase',
                      'MTN - 08012345678',
                      '₦500',
                      '2 hours ago',
                      Icons.phone_android,
                      AppTheme.primaryGreen,
                    ),
                    const Divider(),
                    _buildTransactionItem(
                      context,
                      'Data Bundle',
                      'Airtel - 08012345678',
                      '₦1,000',
                      '1 day ago',
                      Icons.wifi,
                      AppTheme.infoBlue,
                    ),
                    const Divider(),
                    _buildTransactionItem(
                      context,
                      'Electricity',
                      'Ikeja Electric',
                      '₦2,500',
                      '3 days ago',
                      Icons.electric_bolt,
                      AppTheme.warningOrange,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAIChatPrompt(BuildContext context, String service) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Use AI Chat',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.darkGrey,
          ),
        ),
        content: Text(
          'For the best experience, use our AI chat to complete your $service transaction. The AI will guide you through the entire process.',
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

  Widget _buildTransactionItem(
    BuildContext context,
    String title,
    String subtitle,
    String amount,
    String time,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.darkGrey,
                  ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.mediumGrey,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGrey,
                ),
              ),
              Text(
                time,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.mediumGrey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
} 