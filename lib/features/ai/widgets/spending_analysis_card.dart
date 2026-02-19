import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class SpendingAnalysisCard extends StatelessWidget {
  final Map<String, double> categorySpending;
  final double totalSpent;
  final String period;
  final VoidCallback onViewDetails;

  const SpendingAnalysisCard({
    super.key,
    required this.categorySpending,
    required this.totalSpent,
    required this.period,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final sortedCategories = categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreen.withOpacity(0.3),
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
                child: const Icon(
                  Icons.analytics,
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
                      'Spending Analysis',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.primaryWhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      period,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.primaryWhite.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onViewDetails,
                icon: const Icon(
                  Icons.arrow_forward_ios,
                  color: AppTheme.primaryWhite,
                  size: 16,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Total Spent
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryWhite.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  'Total Spent',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.primaryWhite.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '₦${totalSpent.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.primaryWhite,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Top Categories
          Text(
            'Top Spending Categories',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppTheme.primaryWhite,
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: 12),
          
          ...sortedCategories.take(3).map((entry) {
            final percentage = (entry.value / totalSpent * 100);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  // Category Icon
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryWhite.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      _getCategoryIcon(entry.key),
                      color: AppTheme.primaryWhite,
                      size: 16,
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // Category Name
                  Expanded(
                    child: Text(
                      entry.key,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.primaryWhite,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  
                  // Amount
                  Text(
                    '₦${entry.value.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.primaryWhite,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  
                  const SizedBox(width: 8),
                  
                  // Percentage
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryWhite.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.primaryWhite,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          
          const SizedBox(height: 16),
          
          // Insights
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryWhite.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: AppTheme.primaryWhite,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getInsight(sortedCategories),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.primaryWhite.withOpacity(0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'airtime':
        return Icons.phone_android;
      case 'data':
        return Icons.wifi;
      case 'electricity':
        return Icons.electric_bolt;
      case 'food':
        return Icons.restaurant;
      case 'transport':
        return Icons.directions_car;
      case 'shopping':
        return Icons.shopping_bag;
      case 'entertainment':
        return Icons.movie;
      case 'health':
        return Icons.medical_services;
      default:
        return Icons.category;
    }
  }

  String _getInsight(List<MapEntry<String, double>> categories) {
    if (categories.isEmpty) return 'No spending data available';
    
    final topCategory = categories.first;
    final topPercentage = (topCategory.value / totalSpent * 100);
    
    if (topPercentage > 50) {
      return '${topCategory.key} accounts for ${topPercentage.toStringAsFixed(1)}% of your spending. Consider setting a budget!';
    } else if (topPercentage > 30) {
      return 'Your highest expense is ${topCategory.key}. Track your spending to stay on budget.';
    } else {
      return 'Your spending is well distributed across categories. Great job!';
    }
  }
} 