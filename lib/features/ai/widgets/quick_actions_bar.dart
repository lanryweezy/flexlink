import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class QuickActionsBar extends StatelessWidget {
  final Function(String) onActionTap;

  const QuickActionsBar({
    super.key,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.primaryWhite,
        border: Border(
          bottom: BorderSide(
            color: AppTheme.borderGrey,
            width: 1,
          ),
        ),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildQuickAction(
            context,
            'Buy Airtime',
            Icons.phone_android,
            AppTheme.primaryGreen,
            'buy_airtime',
          ),
          const SizedBox(width: 12),
          _buildQuickAction(
            context,
            'Buy Data',
            Icons.wifi,
            AppTheme.infoBlue,
            'buy_data',
          ),
          const SizedBox(width: 12),
          _buildQuickAction(
            context,
            'Electricity',
            Icons.electric_bolt,
            AppTheme.warningOrange,
            'pay_electricity',
          ),
          const SizedBox(width: 12),
          _buildQuickAction(
            context,
            'Balance',
            Icons.account_balance_wallet,
            AppTheme.accentGreen,
            'check_balance',
          ),
          const SizedBox(width: 12),
          _buildQuickAction(
            context,
            'History',
            Icons.history,
            AppTheme.mediumGrey,
            'transaction_history',
          ),
          const SizedBox(width: 12),
          _buildQuickAction(
            context,
            'Link Account',
            Icons.link,
            AppTheme.primaryRed,
            'link_account',
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    String action,
  ) {
    return GestureDetector(
      onTap: () => onActionTap(action),
      child: Container(
        width: 80,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
} 