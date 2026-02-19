import { Transaction, SpendingPatternReport, SpendingCategorySummary, CashFlowForecast } from './types';

// Dummy NIGERIAN_CONTEXT for now
const NIGERIAN_CONTEXT = {
    averageDataSpend: 1000,    // Average data spend in NGN
    dataPlanRecommendation: 'Glo Yakata',
};

// Regex dictionary for transaction categorization
const regexCategories = [
    { category: 'Food', regex: /(?:restaurant|food|dining|grocery|market|supermarket)/i },
    { category: 'Transport', regex: /(?:uber|bolt|lyft|taxi|transport|fuel|petrol|diesel|car|bus|train|flight|airline)/i },
    { category: 'Entertainment', regex: /(?:netflix|spotify|cinema|concert|movie|theatre|game|gaming|music|stream|subscription)/i },
    { category: 'Utilities', regex: /(?:electricity|water|gas|internet|wifi|data|phone|mobile|bill|utility|dstv|gotv|startime)/i },
    { category: 'Shopping', regex: /(?:mall|shop|store|jumia|konga|amazon|clothing|fashion|electronics|gadget)/i },
    { category: 'Health', regex: /(?:hospital|doctor|medical|pharmacy|drug|medicine|health|clinic|dental)/i },
    { category: 'Education', regex: /(?:school|tuition|course|class|tutorial|book|education|training|workshop|seminar)/i },
    { category: 'Misc', regex: /(?:)/i } // Default category for unmatched transactions
];

// Memoization cache for transactions categorization
interface Cache {
    [key: string]: SpendingCategorySummary[];
}

const memoCache: Cache = {};

/**
 * Categorizes transactions using regex pattern matching with memoization
 */
const categorizeTransactions = (transactions: Transaction[]): SpendingCategorySummary[] => {
    // Generate a cache key based on transaction IDs
    const cacheKey = transactions.map(t => t.id).sort().join('|');
    
    // Return cached result if available
    if (memoCache[cacheKey]) {
        return memoCache[cacheKey];
    }
    
    const categorySummary: { [category: string]: number } = {};
    // Initialize all categories with 0
    regexCategories.forEach(({ category }) => {
        categorySummary[category] = 0;
    });

    transactions.forEach(transaction => {
        let matched = false;
        
        regexCategories.forEach(({ category, regex }) => {
            if (regex.test(transaction.description)) {
                categorySummary[category] = (categorySummary[category] || 0) + transaction.amount;
                matched = true;
            }
        });
        
        // If no category matched, put it in Misc
        if (!matched) {
            categorySummary['Misc'] = (categorySummary['Misc'] || 0) + transaction.amount;
        }
    });

    const result = Object.entries(categorySummary)
        .filter(([_, amount]) => amount > 0) // Only include categories with spending
        .map(([category, amount]) => ({
            category,
            amount,
            percentage: 0 // Will be calculated in the analyze function
        }));
    
    // Store in cache
    memoCache[cacheKey] = result;
    return result;
};

// Helper function to calculate moving average
const calculateMovingAverage = (data: number[], windowSize: number): number[] => {
    const movingAverages = [];
    for (let i = 0; i <= data.length - windowSize; i++) {
        const window = data.slice(i, i + windowSize);
        const average = window.reduce((sum, value) => sum + value, 0) / windowSize;
        movingAverages.push(average);
    }
    return movingAverages;
};

// Helper function to analyze spending by weekday
const analyzeWeekdaySpending = (transactions: Transaction[]): {[day: string]: number} => {
    const weekdays = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
    const spendingByDay: {[day: string]: number} = {};
    
    // Initialize all days with 0
    weekdays.forEach(day => spendingByDay[day] = 0);
    
    transactions.forEach(transaction => {
        const date = new Date(transaction.date);
        const day = weekdays[date.getDay()];
        spendingByDay[day] += transaction.amount;
    });
    
    return spendingByDay;
};

// Helper function to analyze seasonal spending
const analyzeSeasonalSpending = (transactions: Transaction[]): {[month: string]: number} => {
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    const spendingByMonth: {[month: string]: number} = {};
    
    // Initialize all months with 0
    months.forEach(month => spendingByMonth[month] = 0);
    
    transactions.forEach(transaction => {
        const date = new Date(transaction.date);
        const month = months[date.getMonth()];
        spendingByMonth[month] += transaction.amount;
    });
    
    return spendingByMonth;
};

// Helper function to detect spending outliers
const detectOutliers = (transactions: Transaction[], categories: SpendingCategorySummary[]): any[] => {
    const outliers = [];
    const categoryAvgs: {[category: string]: number} = {};
    
    // Group transactions by category
    const transactionsByCategory: {[category: string]: Transaction[]} = {};
    
    categories.forEach(cat => {
        transactionsByCategory[cat.category] = [];
    });
    
    transactions.forEach(transaction => {
        for (const {category, regex} of regexCategories) {
            if (regex.test(transaction.description)) {
                if (!transactionsByCategory[category]) {
                    transactionsByCategory[category] = [];
                }
                transactionsByCategory[category].push(transaction);
                break;
            }
        }
    });
    
    // Calculate average transaction amount by category
    Object.entries(transactionsByCategory).forEach(([category, categoryTransactions]) => {
        if (categoryTransactions.length > 0) {
            const totalAmount = categoryTransactions.reduce((sum, t) => sum + t.amount, 0);
            categoryAvgs[category] = totalAmount / categoryTransactions.length;
            
            // Find transactions significantly higher than average (2x the average)
            categoryTransactions.forEach(transaction => {
                if (transaction.amount > categoryAvgs[category] * 2) {
                    outliers.push({
                        category,
                        reason: `Unusually high expenditure (${transaction.amount} vs avg ${categoryAvgs[category].toFixed(2)})`,
                        amount: transaction.amount
                    });
                }
            });
        }
    });
    
    return outliers;
};

// Typo fixed: analyzeSpendigPatterns -> analyzeSpendingPatterns
export const analyzeSpendingPatterns = (transactions: Transaction[]): SpendingPatternReport => {
    // Sort transactions by date
    const sortedTransactions = [...transactions].sort((a, b) => 
        new Date(a.date).getTime() - new Date(b.date).getTime()
    );
    
    const totalSpent = sortedTransactions.reduce((sum, t) => sum + t.amount, 0);
    const categoryBreakdown = categorizeTransactions(sortedTransactions);
    
    // Calculate 7-day moving average for spending trends
    const spendingTrends = calculateMovingAverage(sortedTransactions.map(t => t.amount), 7);
    
    // Calculate the spending by weekday
    const weekdaySpending = analyzeWeekdaySpending(sortedTransactions);
    
    // Calculate seasonal spending
    const seasonalSpending = analyzeSeasonalSpending(sortedTransactions);

    const updatedCategories = categoryBreakdown.map(category => ({
        ...category,
        percentage: (category.amount / totalSpent) * 100
    }));

    // Generate trends based on spending patterns
    const trends = [];
    
    // Identify top spending weekday
    const topWeekday = Object.entries(weekdaySpending)
        .sort((a, b) => b[1] - a[1])[0];
    if (topWeekday) {
        trends.push({
            direction: 'peak',
            changePercentage: (topWeekday[1] / (totalSpent / 7)) * 100 - 100,
            description: `${topWeekday[0]} is your highest spending day of the week.`
        });
    }
    
    // Check if spending is trending up or down (comparing first half vs second half)
    if (sortedTransactions.length >= 10) {
        const midpoint = Math.floor(sortedTransactions.length / 2);
        const firstHalfSpending = sortedTransactions.slice(0, midpoint)
            .reduce((sum, t) => sum + t.amount, 0);
        const secondHalfSpending = sortedTransactions.slice(midpoint)
            .reduce((sum, t) => sum + t.amount, 0);
        
        const changePercent = ((secondHalfSpending - firstHalfSpending) / firstHalfSpending) * 100;
        const direction = changePercent > 0 ? 'increasing' : 'decreasing';
        
        if (Math.abs(changePercent) > 10) {  // Only add if change is significant
            trends.push({
                direction,
                changePercentage: Math.abs(changePercent),
                description: `Your spending is ${direction} by ${Math.abs(changePercent).toFixed(1)}% recently.`
            });
        }
    }
    
    // Add top category insight
    const topCategory = updatedCategories.sort((a, b) => b.amount - a.amount)[0];
    if (topCategory) {
        trends.push({
            direction: 'focus',
            changePercentage: topCategory.percentage,
            description: `Your highest spending category is ${topCategory.category} at ${topCategory.percentage.toFixed(1)}% of total.`
        });
    }

    // Detect outliers in spending patterns
    const outliers = detectOutliers(sortedTransactions, updatedCategories);

    return {
        period: sortedTransactions.length > 0 ? 
            `${sortedTransactions[0]?.date} - ${sortedTransactions[sortedTransactions.length - 1]?.date}` : 
            'No data available',
        totalSpent,
        categoryBreakdown: updatedCategories,
        trends,
        outliers
    };
};

// Keeping the old function name for backward compatibility
export const analyzeSpendigPatterns = analyzeSpendingPatterns;

// Generate personalized insights based on spending patterns and NIGERIAN_CONTEXT
export const generatePersonalizedInsights = (report: SpendingPatternReport): string => {
  const dataSpendComparison = report.totalSpent > NIGERIAN_CONTEXT.averageDataSpend
    ? `Your data spend is ${(report.totalSpent / NIGERIAN_CONTEXT.averageDataSpend).toFixed(2)}x higher than the average Nigerian. Consider the recommended data plan: ${NIGERIAN_CONTEXT.dataPlanRecommendation}.`
    : 'Your data spend is within the average range of Nigerians.';
  
  // Add insights based on category breakdown
  let categoryInsights = '';
  if (report.categoryBreakdown.length > 0) {
    const topCategory = report.categoryBreakdown.sort((a, b) => b.amount - a.amount)[0];
    categoryInsights = `\nYour highest spending category is ${topCategory.category} at ₦${topCategory.amount.toFixed(2)} (${topCategory.percentage.toFixed(1)}% of total).`;
    
    // Add savings potential
    if (topCategory.percentage > 30) {
      categoryInsights += `\nYou could save up to ₦${(topCategory.amount * 0.2).toFixed(2)} by reducing your ${topCategory.category} expenses by 20%.`;
    }
  }
  
  // Add insights based on trends
  let trendInsights = '';
  if (report.trends.length > 0) {
    report.trends.forEach(trend => {
      if (trend.direction === 'increasing' && trend.changePercentage > 15) {
        trendInsights += `\nYour spending is increasing significantly. Consider setting a budget to control expenses.`;
      }
    });
  }
  
  // Add insights based on outliers
  let outlierInsights = '';
  if (report.outliers.length > 0) {
    outlierInsights = `\nWe noticed ${report.outliers.length} unusual spending pattern(s):`;
    report.outliers.slice(0, 3).forEach(outlier => { // Only show top 3 outliers
      outlierInsights += `\n- ${outlier.category}: ₦${outlier.amount.toFixed(2)} (${outlier.reason})`;
    });
  }
  
  return `${dataSpendComparison}${categoryInsights}${trendInsights}${outlierInsights}`;
};

// Generate cash flow forecast based on historical transactions
export const generateCashFlowForecast = (transactions: Transaction[]): CashFlowForecast => {
    // Sort transactions by date
    const sortedTransactions = [...transactions].sort((a, b) => 
        new Date(a.date).getTime() - new Date(b.date).getTime()
    );
    
    // Calculate average income and expenses
    const incomeTransactions = sortedTransactions.filter(t => t.type === 'credit');
    const expenseTransactions = sortedTransactions.filter(t => t.type === 'debit');
    
    const totalIncome = incomeTransactions.reduce((sum, t) => sum + t.amount, 0);
    const totalExpenses = expenseTransactions.reduce((sum, t) => sum + t.amount, 0);
    
    const avgMonthlyIncome = incomeTransactions.length > 0 ? totalIncome / (incomeTransactions.length / 30) : 0;
    const avgMonthlyExpenses = expenseTransactions.length > 0 ? totalExpenses / (expenseTransactions.length / 30) : 0;
    
    // Project next month's income and expenses
    const projectedIncome = Math.round(avgMonthlyIncome);
    const projectedExpenses = Math.round(avgMonthlyExpenses);
    const projectedBalance = projectedIncome - projectedExpenses;
    
    // Analyze expense breakdown by category
    const categorizedExpenses = categorizeTransactions(expenseTransactions);
    const expenseBreakdown = categorizedExpenses.map(category => ({
        category: category.category,
        amount: Math.round(category.amount / (expenseTransactions.length / 30)) // Monthly average
    }));
    
    // Calculate confidence level based on data consistency
    let confidenceLevel = 70; // Base confidence
    
    // Adjust confidence based on data points
    if (sortedTransactions.length > 50) confidenceLevel += 10;
    if (sortedTransactions.length > 100) confidenceLevel += 5;
    
    // Adjust confidence based on consistency of income/expenses
    if (incomeTransactions.length >= 3) {
        const incomeVariance = calculateVariance(incomeTransactions.map(t => t.amount));
        if (incomeVariance < 0.2) confidenceLevel += 5;
        if (incomeVariance > 0.5) confidenceLevel -= 10;
    }
    
    // Cap confidence level
    confidenceLevel = Math.min(95, Math.max(40, confidenceLevel));
    
    // Get current date and add one month for forecast period
    const startDate = new Date();
    const endDate = new Date(startDate);
    endDate.setMonth(endDate.getMonth() + 1);
    
    const formatDate = (date: Date) => {
        return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
    };
    
    return {
        period: `${formatDate(startDate)} to ${formatDate(endDate)}`,
        projectedIncome,
        projectedExpenses,
        projectedBalance,
        details: {
            expenseBreakdown,
            confidenceLevel
        }
    };
};

// Helper function to calculate variance (for confidence level)
function calculateVariance(values: number[]): number {
    if (values.length <= 1) return 0;
    
    const avg = values.reduce((sum, val) => sum + val, 0) / values.length;
    const squareDiffs = values.map(value => {
        const diff = value - avg;
        return diff * diff;
    });
    const avgSquareDiff = squareDiffs.reduce((sum, val) => sum + val, 0) / squareDiffs.length;
    return Math.sqrt(avgSquareDiff) / avg; // Coefficient of variation
}
