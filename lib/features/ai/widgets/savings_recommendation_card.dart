import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class SavingsRecommendationCard extends StatelessWidget {
  final double monthlyIncome;
  final double monthlyExpenses;
  final List<String> recommendations;
  final VoidCallback onSetGoal;

  const SavingsRecommendationCard({
    super.key,
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.recommendations,
    required this.onSetGoal,
  });

  @override
  Widget build(BuildContext context) {
    final monthlySavings = monthlyIncome - monthlyExpenses;
    final savingsRate = monthlyIncome > 0 ? (monthlySavings / monthlyIncome * 100) : 0;
    final isHealthySavings = savingsRate >= 20;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isHealthySavings 
            ? AppTheme.successGradient 
            : AppTheme.warningGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isHealthySavings ? AppTheme.successGreen : AppTheme.warningOrange)
                .withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.primaryWhite.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  isHealthySavings ? Icons.trending_up : Icons.savings,
                  color: AppTheme.primaryWhite,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isHealthySavings ? 'Great Savings!' : 'Savings Opportunity',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.primaryWhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Personalized recommendations',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.primaryWhite.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Financial Overview
          Row(
            children: [
              Expanded(
                child: _buildFinancialMetric(
                  context,
                  'Monthly Income',
                  '₦${monthlyIncome.toStringAsFixed(2)}',
                  Icons.arrow_upward,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildFinancialMetric(
                  context,
                  'Monthly Expenses',
                  '₦${monthlyExpenses.toStringAsFixed(2)}',
                  Icons.arrow_downward,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Savings Rate
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryWhite.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Monthly Savings',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.primaryWhite.withOpacity(0.8),
                      ),
                    ),
                    Text(
                      '${savingsRate.toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.primaryWhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '₦${monthlySavings.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.primaryWhite,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (savingsRate / 100).clamp(0.0, 1.0),
                  backgroundColor: AppTheme.primaryWhite.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.primaryWhite,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Recommendations
          Text(
            'Recommendations',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppTheme.primaryWhite,
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: 12),
          
          ...recommendations.map((recommendation) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryWhite,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      recommendation,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.primaryWhite.withOpacity(0.9),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          
          const SizedBox(height: 20),
          
          // Action Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onSetGoal,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryWhite,
                foregroundColor: isHealthySavings 
                    ? AppTheme.successGreen 
                    : AppTheme.warningOrange,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Set Savings Goal',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialMetric(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primaryWhite.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: AppTheme.primaryWhite,
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.primaryWhite.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppTheme.primaryWhite,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
} 