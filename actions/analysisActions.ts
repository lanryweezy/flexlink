import React from 'react';
import { AppState, ActionUpdates, ChatMessage, CreditReport, FraudReport, InvestmentPortfolio, Transaction } from '../types';
import CreditReportCard from '../components/CreditReportCard';
import FraudReportCard from '../components/FraudReportCard';
import InvestmentAdviceCard from '../components/InvestmentAdviceCard';

// --- Credit Score Simulation ---
export const executeGetCreditScore = (params: any, state: AppState): ActionUpdates => {
    const { accounts, transactions } = state;

    // Simulate feature extraction
    const accountAgeMonths = 18; // Simulated
    const paymentHistory = transactions.filter(t => t.type === 'debit').length;
    const creditUtilization = accounts.reduce((sum, acc) => sum + acc.balance, 0) / 1000000; // Simplified
    const savingsRate = (accounts.find(a => a.type === 'Savings')?.balance || 0) / state.totalBalance;

    // Simulate scoring model
    let score = 500;
    if (accountAgeMonths > 12) score += 50;
    if (paymentHistory > 10) score += 80;
    if (creditUtilization < 0.3) score += 120;
    if (savingsRate > 0.2) score += 60;
    score = Math.min(850, Math.max(300, score + Math.random() * 50)); // Add randomness and clamp

    const getTier = (s: number): CreditReport['tier'] => {
        if (s >= 750) return 'Excellent';
        if (s >= 680) return 'Good';
        if (s >= 580) return 'Fair';
        return 'Poor';
    };
    
    const creditReport: CreditReport = {
        score: Math.floor(score),
        tier: getTier(score),
        factors: {
            positive: ["Consistent account activity", "Low credit utilization"],
            negative: ["Limited credit history age"],
        },
        recommendations: [
            "Continue making payments on time.",
            "Try to keep your credit utilization low.",
            "Consider a secured credit product to build more history."
        ],
        generatedAt: new Date().toISOString(),
    };

    const reportMessage: ChatMessage = {
        id: `${Date.now()}-credit-report`,
        sender: 'ai',
        component: React.createElement(CreditReportCard, { details: creditReport }),
    };

    return { message: reportMessage };
};

// --- Fraud Risk Simulation ---
export const executeCheckFraudRisk = (params: any, state: AppState): ActionUpdates => {
    const { transactionId } = params;
    const transaction = state.transactions.find(t => t.id === transactionId);

    if (!transaction) {
        return { message: { id: Date.now().toString(), sender: 'ai', text: "Sorry, I couldn't find that transaction to analyze." } };
    }

    // Simulate fraud detection model
    let fraudProbability = 0.05; // Base probability
    if (transaction.amount > 100000) fraudProbability += 0.2;
    if (new Date(transaction.date).getHours() < 6) fraudProbability += 0.15; // Late night
    if (transaction.description.toLowerCase().includes('gift card')) fraudProbability += 0.3;

    fraudProbability = Math.min(0.95, fraudProbability + Math.random() * 0.1);

    const getRiskLevel = (p: number): FraudReport['riskLevel'] => {
        if (p > 0.7) return 'Critical';
        if (p > 0.5) return 'High';
        if (p > 0.2) return 'Medium';
        return 'Low';
    };

    const fraudReport: FraudReport = {
        transaction,
        fraudProbability,
        riskLevel: getRiskLevel(fraudProbability),
        reasons: fraudProbability > 0.2 ? ["Unusual transaction time", "High transaction amount compared to average"] : ["Transaction appears normal"],
        generatedAt: new Date().toISOString(),
    };

    const reportMessage: ChatMessage = {
        id: `${Date.now()}-fraud-report`,
        sender: 'ai',
        component: React.createElement(FraudReportCard, { details: fraudReport }),
    };

    return { message: reportMessage };
};

// --- Investment Advice Simulation ---
export const executeGetInvestmentAdvice = (params: any, state: AppState): ActionUpdates => {
    const { risk_preference } = params;

    let allocation: InvestmentPortfolio['allocation'];
    
    switch (risk_preference) {
        case 'aggressive':
            allocation = [
                { asset: 'Nigerian Stocks', percentage: 50, color: '#34d399' },
                { asset: 'International Stocks', percentage: 30, color: '#60a5fa' },
                { asset: 'Nigerian Bonds', percentage: 10, color: '#f87171' },
                { asset: 'Real Estate', percentage: 5, color: '#facc15' },
                { asset: 'Crypto', percentage: 5, color: '#c084fc' },
            ];
            break;
        case 'conservative':
             allocation = [
                { asset: 'Nigerian Stocks', percentage: 20, color: '#34d399' },
                { asset: 'International Stocks', percentage: 10, color: '#60a5fa' },
                { asset: 'Nigerian Bonds', percentage: 50, color: '#f87171' },
                { asset: 'Real Estate', percentage: 15, color: '#facc15' },
                { asset: 'Cash/Money Market', percentage: 5, color: '#9ca3af' },
            ];
            break;
        case 'moderate':
        default:
             allocation = [
                { asset: 'Nigerian Stocks', percentage: 35, color: '#34d399' },
                { asset: 'International Stocks', percentage: 25, color: '#60a5fa' },
                { asset: 'Nigerian Bonds', percentage: 30, color: '#f87171' },
                { asset: 'Real Estate', percentage: 10, color: '#facc15' },
            ];
            break;
    }
    
    const investmentPortfolio: InvestmentPortfolio = {
        riskProfile: risk_preference.charAt(0).toUpperCase() + risk_preference.slice(1),
        allocation,
        recommendedFunds: [
            { type: 'Equity', name: 'Stanbic IBTC Nigerian Equity Fund', allocation: allocation.find(a=>a.asset === 'Nigerian Stocks')?.percentage || 0 },
            { type: 'Fixed Income', name: 'FBNQuest Money Market Fund', allocation: allocation.find(a=>a.asset === 'Nigerian Bonds')?.percentage || 0 },
            { type: 'Alternative', name: 'Real Estate Investment Trust (REIT)', allocation: allocation.find(a=>a.asset === 'Real Estate')?.percentage || 0 },
        ],
        marketOutlook: "The Nigerian market shows cautious optimism, with potential growth in tech and consumer goods sectors.",
        generatedAt: new Date().toISOString(),
    };
    
    const reportMessage: ChatMessage = {
        id: `${Date.now()}-investment-advice`,
        sender: 'ai',
        component: React.createElement(InvestmentAdviceCard, { details: investmentPortfolio }),
    };

    return { message: reportMessage };
};