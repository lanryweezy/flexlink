import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ActionSuggestionChips extends StatelessWidget {
  final Function(String) onChipTap;

  const ActionSuggestionChips({
    super.key,
    required this.onChipTap,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildSuggestionChip(
            context,
            'Buy Airtime',
            Icons.phone_android,
            AppTheme.primaryGreen,
          ),
          const SizedBox(width: 8),
          _buildSuggestionChip(
            context,
            'Buy Data',
            Icons.wifi,
            AppTheme.infoBlue,
          ),
          const SizedBox(width: 8),
          _buildSuggestionChip(
            context,
            'Check Balance',
            Icons.account_balance_wallet,
            AppTheme.accentGreen,
          ),
          const SizedBox(width: 8),
          _buildSuggestionChip(
            context,
            'Transaction History',
            Icons.history,
            AppTheme.mediumGrey,
          ),
          const SizedBox(width: 8),
          _buildSuggestionChip(
            context,
            'Link Account',
            Icons.link,
            AppTheme.primaryRed,
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
  ) {
    return GestureDetector(
      onTap: () => onChipTap(label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
} 