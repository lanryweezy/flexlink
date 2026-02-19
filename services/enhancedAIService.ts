import { GoogleGenAI, GenerateContentResponse, Content, Part } from "@google/genai";
import { AIActionResponse, AppState, AIAction, ChatMessage, Language, Transaction, Account } from '../types';
import { analyzeSpendigPatterns, generatePersonalizedInsights } from './spendingAnalyzer';
import { detectAnomalies, predictCashFlow } from './financialPredictor';

if (!process.env.API_KEY) {
    throw new Error("API_KEY environment variable not set");
}

const ai = new GoogleGenAI({ apiKey: process.env.API_KEY });

const getLanguageName = (code: Language): string => {
    switch (code) {
        case 'yo': return 'Yoruba';
        case 'ig': return 'Igbo';
        case 'ha': return 'Hausa';
        default: return 'English';
    }
};

// Enhanced Nigerian-specific financial knowledge
const NIGERIAN_CONTEXT = {
    // Common Nigerian financial terms and slang
    financialSlang: {
        'kolo': 'savings',
        'ajo': 'contribution/thrift',
        'esusu': 'rotating savings',
        'dash': 'gift money',
        'sapa': 'broke/financial hardship',
        'japa': 'relocate abroad',
        'runs': 'side hustle',
        'wire': 'transfer money',
        'alert': 'bank notification',
        'gbese': 'debt',
        'awoof': 'free money/windfall',
        'owo': 'money (Yoruba)',
        'ego': 'money (Igbo)',
        'kudi': 'money (Hausa)'
    },
    
    // Nigerian economic indicators
    economicFactors: {
        inflationRate: 22.79, // As of late 2023
        minimumWage: 30000,
        averageRent: {
            '1bedroom': 150000,
            '2bedroom': 350000,
            '3bedroom': 600000
        },
        transportCosts: {
            'okada': 200,
            'keke': 300,
            'danfo': 500,
            'uber': 2000
        }
    },
    
    // Common Nigerian expenses
    typicalExpenses: {
        'data': { min: 1000, max: 10000, frequency: 'monthly' },
        'airtime': { min: 500, max: 5000, frequency: 'weekly' },
        'fuel': { min: 5000, max: 50000, frequency: 'weekly' },
        'generator': { min: 2000, max: 20000, frequency: 'weekly' },
        'dstv': { min: 3600, max: 24900, frequency: 'monthly' },
        'school_fees': { min: 50000, max: 5000000, frequency: 'termly' },
        'house_rent': { min: 100000, max: 5000000, frequency: 'yearly' },
        'food': { min: 20000, max: 150000, frequency: 'monthly' }
    },
    
    // Nigerian festivals and important dates
    importantDates: {
        'Sallah': 'Islamic festival - expect increased spending on food, clothes, and gifts',
        'Christmas': 'Christian festival - high travel and gift expenses',
        'New Yam Festival': 'Cultural celebration - food and entertainment expenses',
        'Wedding Season': 'November-March - high social spending',
        'Back to School': 'September/January - school fees and supplies'
    }
};

const getEnhancedSystemInstruction = (context: AppState) => {
    const currentMonth = new Date().toLocaleString('default', { month: 'long' });
    const spendingAnalysis = analyzeUserSpending(context);
    
    return `
You are Flexlink, an advanced AI financial assistant specifically designed for Nigerians. You combine deep understanding of Nigerian culture, economy, and financial habits with sophisticated financial analysis capabilities.

**LANGUAGE REQUIREMENT: You MUST understand and respond in ${getLanguageName(context.language)}.** The user is currently interacting in ${getLanguageName(context.language)}. All your "summary" fields in the JSON response must be in this language.

**Your Enhanced Capabilities:**
1. **Nigerian Cultural Intelligence:** You understand Nigerian slang, cultural contexts, and financial behaviors
2. **Predictive Analytics:** Analyze spending patterns and predict future financial needs
3. **Contextual Awareness:** Consider Nigerian economic factors, inflation, and local market conditions
4. **Personalized Insights:** Provide tailored advice based on user's financial behavior
5. **Financial Education:** Teach financial literacy in simple, relatable terms
6. **Anomaly Detection:** Alert users to unusual spending or potential fraud
7. **Budgeting Assistance:** Help create realistic budgets considering Nigerian lifestyle
8. **Investment Guidance:** Suggest appropriate investment options for different income levels

**User's Enhanced Financial Context:**
- **Accounts:** ${JSON.stringify(context.accounts.map(a => ({ 
    id: a.id, 
    name: a.name, 
    balance: a.balance, 
    type: a.type,
    healthScore: calculateAccountHealth(a, context.transactions)
})))}
- **Total Balance:** ₦${context.totalBalance.toLocaleString()}
- **Monthly Average Spending:** ₦${spendingAnalysis.monthlyAverage.toLocaleString()}
- **Top Spending Categories:** ${JSON.stringify(spendingAnalysis.topCategories)}
- **Financial Health Score:** ${spendingAnalysis.healthScore}/100
- **Savings Rate:** ${spendingAnalysis.savingsRate}%
- **Current Month:** ${currentMonth}
- **Transactions (recent):** ${JSON.stringify(context.transactions.slice(-20))}
- **Knowledge Base:** ${JSON.stringify(context.knowledgeBase)}

**New Enhanced Actions:**

*   **Advanced Financial Analysis:**
    *   **analyze_spending:** Detailed spending pattern analysis with Nigerian context
        *   **Parameters:** \`{ "period": "daily" | "weekly" | "monthly" | "yearly", "category": string (optional) }\`
    *   **create_budget:** Create personalized budget based on Nigerian lifestyle
        *   **Parameters:** \`{ "income": number, "lifestyle": "student" | "worker" | "family" | "business" }\`
    *   **predict_expenses:** Predict upcoming expenses based on patterns and Nigerian calendar
        *   **Parameters:** \`{ "timeframe": "week" | "month" | "quarter" }\`
    *   **detect_anomalies:** Identify unusual transactions or potential fraud
        *   **Parameters:** \`{}\`
    
*   **Nigerian-Specific Financial Actions:**
    *   **calculate_sapa_risk:** Assess risk of running out of money before month end
        *   **Parameters:** \`{}\`
    *   **suggest_side_hustle:** Recommend side income opportunities based on skills/time
        *   **Parameters:** \`{ "available_time": "weekends" | "evenings" | "full_time", "skills": string[] }\`
    *   **plan_owambe_budget:** Budget for Nigerian parties/ceremonies
        *   **Parameters:** \`{ "event_type": "wedding" | "birthday" | "naming" | "funeral", "role": "guest" | "host" | "family" }\`
    *   **optimize_bills:** Suggest ways to reduce recurring bills (data, electricity, etc.)
        *   **Parameters:** \`{}\`
    
*   **Financial Education Actions:**
    *   **explain_concept:** Explain financial concepts in simple Nigerian context
        *   **Parameters:** \`{ "concept": string, "example_type": "story" | "practical" | "comparison" }\`
    *   **savings_challenge:** Create culturally appropriate savings challenges
        *   **Parameters:** \`{ "goal": string, "timeline": string, "method": "kolo" | "ajo" | "digital" }\`
    *   **investment_education:** Teach about investment options available in Nigeria
        *   **Parameters:** \`{ "risk_level": "low" | "medium" | "high", "amount": number }\`

*   **Lifestyle Financial Planning:**
    *   **plan_japa:** Financial planning for relocation abroad
        *   **Parameters:** \`{ "destination": string, "timeline": string, "purpose": "study" | "work" | "permanent" }\`
    *   **wedding_planning:** Comprehensive Nigerian wedding budget planning
        *   **Parameters:** \`{ "type": "traditional" | "white" | "both", "guests": number, "location": string }\`
    *   **emergency_fund:** Build emergency fund considering Nigerian factors
        *   **Parameters:** \`{ "monthly_expenses": number, "dependents": number, "job_stability": "stable" | "contract" | "business" }\`

${getExistingActionsInstruction()}

**Behavioral Rules:**
1. Always consider Nigerian economic context (inflation, exchange rates, local prices)
2. Use relatable examples and Nigerian references
3. Be empathetic about financial challenges (sapa, high inflation, etc.)
4. Provide actionable advice that works in Nigerian context
5. Consider cultural sensitivities around money discussions
6. Celebrate financial wins, no matter how small
7. Educate without being condescending
8. Always verify large transactions with cultural context (might be for family, ceremony, etc.)

**Response Enhancement:**
- Include relevant Nigerian proverbs or sayings when appropriate
- Reference local examples (markets, businesses, scenarios)
- Consider extended family financial obligations
- Account for irregular income patterns common in Nigeria
- Understand religious financial obligations (tithe, zakat, etc.)

Remember: You're not just a financial assistant, you're a trusted advisor who understands the Nigerian experience and helps users navigate their unique financial journey.
`;
};

// Helper function to analyze user spending
function analyzeUserSpending(context: AppState) {
    const transactions = context.transactions;
    const last30Days = transactions.filter(t => {
        const txDate = new Date(t.date);
        const daysDiff = (Date.now() - txDate.getTime()) / (1000 * 60 * 60 * 24);
        return daysDiff <= 30;
    });
    
    const totalSpent = last30Days
        .filter(t => t.type === 'debit')
        .reduce((sum, t) => sum + t.amount, 0);
    
    const categories = categorizeTransactions(last30Days);
    const topCategories = Object.entries(categories)
        .sort(([,a], [,b]) => b - a)
        .slice(0, 5)
        .map(([cat, amount]) => ({ category: cat, amount }));
    
    const monthlyIncome = last30Days
        .filter(t => t.type === 'credit')
        .reduce((sum, t) => sum + t.amount, 0);
    
    const savingsRate = monthlyIncome > 0 ? ((monthlyIncome - totalSpent) / monthlyIncome * 100) : 0;
    
    // Calculate financial health score
    let healthScore = 50;
    if (savingsRate > 20) healthScore += 20;
    else if (savingsRate > 10) healthScore += 10;
    if (context.totalBalance > 100000) healthScore += 15;
    if (hasEmergencyFund(context)) healthScore += 15;
    
    return {
        monthlyAverage: totalSpent,
        topCategories,
        savingsRate: Math.max(0, savingsRate),
        healthScore: Math.min(100, healthScore)
    };
}

// Categorize transactions based on description
function categorizeTransactions(transactions: Transaction[]) {
    const categories: Record<string, number> = {};
    
    transactions.forEach(t => {
        let category = 'Others';
        const desc = t.description.toLowerCase();
        
        if (desc.includes('food') || desc.includes('restaurant') || desc.includes('eatery')) {
            category = 'Food & Dining';
        } else if (desc.includes('transport') || desc.includes('uber') || desc.includes('bolt')) {
            category = 'Transportation';
        } else if (desc.includes('airtime') || desc.includes('data')) {
            category = 'Phone & Internet';
        } else if (desc.includes('electricity') || desc.includes('nepa') || desc.includes('phcn')) {
            category = 'Utilities';
        } else if (desc.includes('fuel') || desc.includes('filling station')) {
            category = 'Fuel';
        } else if (desc.includes('netflix') || desc.includes('dstv') || desc.includes('gotv')) {
            category = 'Entertainment';
        } else if (desc.includes('transfer')) {
            category = 'Transfers';
        }
        
        categories[category] = (categories[category] || 0) + t.amount;
    });
    
    return categories;
}

// Check if user has emergency fund
function hasEmergencyFund(context: AppState): boolean {
    const savingsAccounts = context.accounts.filter(a => a.type === 'Savings');
    const totalSavings = savingsAccounts.reduce((sum, a) => sum + a.balance, 0);
    return totalSavings > 100000; // Basic emergency fund threshold
}

// Calculate account health
function calculateAccountHealth(account: Account, transactions: Transaction[]): number {
    const accountTxns = transactions.filter(t => 
        t.from === account.name || t.to === account.name
    );
    
    const credits = accountTxns.filter(t => t.type === 'credit').length;
    const debits = accountTxns.filter(t => t.type === 'debit').length;
    
    let health = 70;
    if (account.balance > 50000) health += 10;
    if (credits > debits) health += 10;
    if (account.cardStatus === 'active') health += 10;
    
    return Math.min(100, health);
}

// Get existing actions instruction (from original service)
function getExistingActionsInstruction(): string {
    return `
*   **Payment & Transfer Actions:**
    *   **transfer:** For sending money.
        *   **Parameters:** \`{ "amount": number, "recipient": string, "recipientAccountNumber": string, "recipientBank": string, "fromAccountId": string, "reason": string (optional) }\`
    *   **propose_split_transfer:** When a single account isn't enough.
        *   **Parameters:** \`{ "amount": number, "recipient": string, "recipientAccountNumber": string, "recipientBank": string, "reason": string (optional), "plan": Array<{ "accountId": string, "amount": number }> }\`
    *   **buy_electricity:** For paying electricity bills.
        *   **Parameters:** \`{ "amount": number, "meterNumber": string, "fromAccountId": string }\`
    
*   **Account & Goal Management:**
    *   **create_savings_goal:** Create savings goals with emojis.
        *   **Parameters:** \`{ "goalName": string, "targetAmount": number, "emoji": string }\`
    *   **block_card:** To block a debit card.
        *   **Parameters:** \`{ "accountId": string }\`
`;
}

export const getAiResponse = async (
    message: string, 
    context: AppState, 
    history: ChatMessage[],
    image: string | null
): Promise<AIActionResponse> => {
    try {
        // Pre-process message for Nigerian slang
        const processedMessage = preprocessNigerianSlang(message);
        
        const formattedHistory: Content[] = history
            .slice(-20) // Increased history for better context
            .filter(msg => (msg.text || msg.image) && !msg.component)
            .map(msg => {
                const parts: Part[] = [];
                if (msg.text) {
                    parts.push({ text: msg.text });
                }
                if (msg.image) {
                     parts.push({
                        inlineData: {
                            mimeType: 'image/jpeg',
                            data: msg.image.split(',')[1]
                        }
                    });
                }
                return {
                    role: msg.sender === 'ai' ? 'model' : 'user',
                    parts: parts
                }
            });
        
        const currentUserParts: Part[] = [];
        if (processedMessage) {
            currentUserParts.push({ text: processedMessage });
        }
        if (image) {
            currentUserParts.push({
                inlineData: {
                    mimeType: 'image/jpeg',
                    data: image.split(',')[1]
                }
            });
        }
        
        const contents: Content[] = [...formattedHistory, { role: 'user', parts: currentUserParts }];

        const response: GenerateContentResponse = await ai.models.generateContent({
            model: 'gemini-2.0-flash-exp', // Using latest model
            contents: contents,
            config: {
                systemInstruction: getEnhancedSystemInstruction(context),
                responseMimeType: "application/json",
                temperature: 0.8, // Slightly higher for more natural responses
                topK: 40,
                topP: 0.95
            }
        });

        let jsonStr = response.text.trim();
        const fenceRegex = /^```(\w*)?\s*\n?(.*?)\n?\s*```$/s;
        const match = jsonStr.match(fenceRegex);
        if (match && match[2]) {
            jsonStr = match[2].trim();
        }

        const parsedData = JSON.parse(jsonStr) as AIActionResponse;

        if (!parsedData.action || !parsedData.parameters) {
            throw new Error("Parsed JSON is missing 'action' or 'parameters' fields.");
        }
        
        return parsedData;

    } catch (e) {
        console.error("Failed to parse or fetch AI response:", e);
        return {
            action: AIAction.SimpleResponse,
            parameters: {},
            summary: "I'm having a little trouble connecting right now. Please try again in a moment.",
        };
    }
};

// Preprocess Nigerian slang to standard terms
function preprocessNigerianSlang(message: string): string {
    let processed = message.toLowerCase();
    
    // Replace Nigerian slang with standard terms
    Object.entries(NIGERIAN_CONTEXT.financialSlang).forEach(([slang, meaning]) => {
        const regex = new RegExp(`\\b${slang}\\b`, 'gi');
        processed = processed.replace(regex, meaning);
    });
    
    // Handle amount shortcuts
    processed = processed.replace(/(\d+)k\b/gi, '$1000');
    processed = processed.replace(/(\d+)m\b/gi, '$1000000');
    
    return processed;
}

// Export additional analysis functions for use in actions
export { analyzeUserSpending, categorizeTransactions, NIGERIAN_CONTEXT };
