import React from 'react';

export type Language = 'en' | 'yo' | 'ig' | 'ha';

export type SettingsView = 'menu' | 'profile' | 'security' | 'knowledge_base' | 'command_guide' | 'language';

export interface SavingsGoal {
  id: string;
  name: string;
  emoji: string;
  targetAmount: number;
  currentAmount: number;
  createdAt: string;
  status: 'active' | 'completed';
}

export interface Account {
  id: string;
  name: string; // Bank Name, e.g., "Opay"
  logo: string;
  balance: number;
  type: 'Savings' | 'Current';
  accountName: string; // User's name, e.g., "Babatunde Ade"
  accountNumber: string; // The 10-digit account number
  cardNumber: string;
  cardStatus: 'active' | 'blocked';
  brandColor: string;
  savingsGoals?: SavingsGoal[];
}

export interface Transaction {
  id: string;
  type: 'debit' | 'credit';
  amount: number;
  date: string;
  description: string;
  status: 'completed' | 'pending' | 'failed';
  from?: string;
  to?: string;
  fee?: number;
}

export interface ChatMessage {
    id: string;
    sender: 'user' | 'ai';
    text?: string;
    image?: string | null;
    component?: React.ReactNode;
    actions?: { text: string, onClick: () => void }[];
    actionsEnabled?: boolean;
}

export enum AIAction {
    Transfer = 'transfer',
    BuyElectricity = 'buy_electricity',
    BlockCard = 'block_card',
    RequestStatement = 'request_statement',
    SimpleResponse = 'simple_response',
    InsufficientFunds = 'insufficient_funds',
    Clarification = 'clarification',
    RequestOtp = 'request_otp',
    ProposeSplitTransfer = 'propose_split_transfer',
    ExecuteSplitTransfer = 'execute_split_transfer',
    CreateSavingsGoal = 'create_savings_goal',
    ContributeToSavingsGoal = 'contribute_to_savings_goal',
    DeleteSavingsGoal = 'delete_savings_goal',
    ProposeSaveKnowledge = 'propose_save_knowledge',
    SaveKnowledge = 'save_knowledge',
    DeleteKnowledge = 'delete_knowledge',
    GetCreditScore = 'get_credit_score',
    CheckFraudRisk = 'check_fraud_risk',
    GetInvestmentAdvice = 'get_investment_advice',
    RequestApplePay = 'request_apple_pay',
    // Enhanced Nigerian-specific actions
    AnalyzeSpending = 'analyze_spending',
    CreateBudget = 'create_budget',
    PredictExpenses = 'predict_expenses',
    DetectAnomalies = 'detect_anomalies',
    CalculateSapaRisk = 'calculate_sapa_risk',
    SuggestSideHustle = 'suggest_side_hustle',
    PlanOwambeBudget = 'plan_owambe_budget',
    OptimizeBills = 'optimize_bills',
    ExplainConcept = 'explain_concept',
    SavingsChallenge = 'savings_challenge',
    InvestmentEducation = 'investment_education',
    PlanJapa = 'plan_japa',
    WeddingPlanning = 'wedding_planning',
    EmergencyFund = 'emergency_fund',
}

export interface AIActionResponse {
    action: AIAction;
    parameters: any;
    summary: string;
}

export interface ActionUpdates {
    accounts?: Account[];
    transactions?: Transaction[];
    message?: ChatMessage;
    knowledgeBase?: KnowledgeBase;
}

export type ActionExecutor = (params: any, state: AppState) => ActionUpdates;

export interface AppState {
    accounts: Account[];
    transactions: Transaction[];
    totalBalance: number;
    balancesVisible: boolean;
    knowledgeBase: KnowledgeBase;
    language: Language;
}

export interface OtpDetails {
    action: AIAction;
    parameters: any;
    summary: string;
}

export interface ReceiptDetails {
  type: 'transfer' | 'split_transfer';
  amount: number;
  recipient: string; // The display name or alias, e.g., "Mom"
  recipientAccountNumber?: string; // The resolved account number
  recipientBank?: string; // The resolved bank name
  senderAccount: string; // For single transfers, or a summary like "Multiple Accounts" for split
  transactionId: string;
  date: string;
  plan?: { accountId: string, amount: number, accountName: string }[];
}

export interface TokenDetails {
    type: 'electricity';
    amount: number;
    meterNumber: string;
    token: string;
    transactionId: string;
    date: string;
}

export interface KnowledgeItem {
    id: string;
    type: 'recipient_alias';
    name: string;
    value: {
        accountNumber: string;
        bankName: string;
    };
    createdAt: string;
}

export type KnowledgeBase = KnowledgeItem[];

export interface CreditReport {
    score: number;
    tier: 'Excellent' | 'Good' | 'Fair' | 'Poor';
    factors: {
        positive: string[];
        negative: string[];
    };
    recommendations: string[];
    generatedAt: string;
}

export interface FraudReport {
    transaction: Transaction;
    fraudProbability: number;
    riskLevel: 'Critical' | 'High' | 'Medium' | 'Low';
    reasons: string[];
    generatedAt: string;
}

export interface InvestmentPortfolio {
    riskProfile: 'Conservative' | 'Moderate' | 'Aggressive';
    allocation: { asset: string, percentage: number, color: string }[];
    recommendedFunds: { type: string, name: string, allocation: number }[];
    marketOutlook: string;
    generatedAt: string;
}

export interface ApplePayDetails {
    amount: number;
    toAccountId: string;
}

/**
 * Analytics Output Contracts
 * These interfaces standardize data exchanged between services and UI/AI layers
 */

/**
 * Represents a summary of spending for a specific category
 */
export interface SpendingCategorySummary {
    /** The name of the spending category */
    category: string;
    /** The total amount spent in this category */
    amount: number;
    /** The percentage of total spending this category represents */
    percentage: number;
}

/**
 * Represents a comprehensive spending pattern analysis report
 */
export interface SpendingPatternReport {
    /** The time period covered by this report (e.g., "Jan 2023", "Q1 2023") */
    period: string;
    /** The total amount spent during the period */
    totalSpent: number;
    /** Breakdown of spending by category */
    categoryBreakdown: SpendingCategorySummary[];
    /** Analysis of spending trends over time */
    trends: {
        /** Direction of spending trend (e.g., "increasing", "decreasing", "stable") */
        direction: string;
        /** Percentage change compared to previous period */
        changePercentage: number;
        /** Additional context about the trend */
        description: string;
    }[];
    /** Unusual spending patterns detected */
    outliers: {
        /** The category with unusual spending */
        category: string;
        /** Why this is considered an outlier */
        reason: string;
        /** The amount that makes this an outlier */
        amount: number;
    }[];
}

/**
 * Represents a forecast of future cash flow
 */
export interface CashFlowForecast {
    /** The future time period this forecast covers */
    period: string;
    /** Projected income during the period */
    projectedIncome: number;
    /** Projected expenses during the period */
    projectedExpenses: number;
    /** Projected account balance at the end of the period */
    projectedBalance: number;
    /** Additional details about the forecast */
    details?: {
        /** Breakdown of income sources */
        incomeBreakdown?: {
            /** Source of income */
            source: string;
            /** Projected amount */
            amount: number;
        }[];
        /** Breakdown of expense categories */
        expenseBreakdown?: {
            /** Expense category */
            category: string;
            /** Projected amount */
            amount: number;
        }[];
        /** Confidence level of the forecast (0-100) */
        confidenceLevel?: number;
    };
}

/**
 * Represents an alert for anomalous financial activity
 */
export interface AnomalyAlert {
    /** Unique identifier for the transaction that triggered this alert */
    transactionId: string;
    /** Probability that this transaction is anomalous (0-1) */
    probability: number;
    /** Reasons why this transaction was flagged */
    reasons: string[];
    /** Severity level of the anomaly ("low", "medium", "high", "critical") */
    severity: 'low' | 'medium' | 'high' | 'critical';
    /** Optional additional context about the anomaly */
    context?: {
        /** Transaction details */
        transaction?: {
            /** Transaction amount */
            amount: number;
            /** Transaction date */
            date: string;
            /** Merchant or recipient */
            merchant: string;
            /** Transaction category */
            category: string;
        };
        /** Historical patterns that make this anomalous */
        historicalContext?: string;
    };
}
