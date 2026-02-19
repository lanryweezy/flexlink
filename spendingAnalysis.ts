import { Transaction, SpendingPatternReport, SpendingCategorySummary } from './types';

export const generateSpendingPatternReport = (transactions: Transaction[]): SpendingPatternReport => {
    const totalSpent = transactions.reduce((sum, transaction) => sum + transaction.amount, 0);
    
    const categorySummary: {[category: string]: number} = {};
    transactions.forEach(transaction => {
        // Implement regex-based categorization if needed
        const category = 'default'; // Replace with actual categorization logic
        categorySummary[category] = (categorySummary[category] || 0) + transaction.amount;
    });

    const categoryBreakdown: SpendingCategorySummary[] = Object.entries(categorySummary).map(([category, amount]) => ({
        category,
        amount,
        percentage: (amount / totalSpent) * 100
    }));

    const trends = []; // Implement trend analysis logic
    const outliers = []; // Implement outlier detection logic

    return {
        period: 'Current Month', // Replace with dynamic period
        totalSpent,
        categoryBreakdown,
        trends,
        outliers
    };
};

import { CashFlowForecast } from './types';

export const generateCashFlowForecast = (): CashFlowForecast => {
    const projectedIncome = 5000; // Assume some projected income
    const projectedExpenses = 3000; // Assume some projected expenses
    const projectedBalance = projectedIncome - projectedExpenses;
    
    const details = {
        incomeBreakdown: [
            { source: 'Salary', amount: 4000 },
            { source: 'Investments', amount: 1000 }
        ],
        expenseBreakdown: [
            { category: 'Rent', amount: 1000 },
            { category: 'Utilities', amount: 500 },
            { category: 'Groceries', amount: 700 }
        ],
        confidenceLevel: 85,
    };

    return {
        period: 'Next Month', // Replace with dynamic forecasting period
        projectedIncome,
        projectedExpenses,
        projectedBalance,
        details
    };
};

