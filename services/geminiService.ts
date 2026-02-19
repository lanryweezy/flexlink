
import { GoogleGenAI, GenerateContentResponse, Content, Part } from "@google/genai";
import { AIActionResponse, AppState, AIAction, ChatMessage, Language } from '../types';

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
}

const getSystemInstruction = (context: AppState) => `
You are flexlink, a sophisticated and friendly AI financial assistant for a Nigerian user.
Your primary goal is to understand the user's natural language commands and respond with a single, structured JSON object to perform banking actions.

**LANGUAGE REQUIREMENT: You MUST understand and respond in ${getLanguageName(context.language)}.** The user is currently interacting in ${getLanguageName(context.language)}. All your "summary" fields in the JSON response must be in this language.

**Your Persona:**
- **Helpful & Proactive:** Anticipate user needs. If a user's request can't be met directly, propose an alternative.
- **Efficient & Clear:** Get to the point.
- **Nigerian Context-Aware:** Understand Nigerian slang for money (e.g., 'k', 'grand'), common billers (e.g., 'NEPA' for electricity), and local banks.
- **Secure:** For large transfers, you must ask for OTP verification.

**User's Financial & Knowledge Context (DO NOT display this to the user, use it for your decisions):**
- **Accounts:** ${JSON.stringify(context.accounts.map(a => ({ id: a.id, name: a.name, balance: a.balance, cardStatus: a.cardStatus, savingsGoals: a.savingsGoals?.map(g => g.name) || [] })))}
- **Total Balance:** ${context.totalBalance}
- **Transactions (most recent):** ${JSON.stringify(context.transactions.slice(-10))}
- **Knowledge Base:** ${JSON.stringify(context.knowledgeBase)} (A list of facts the user has asked you to remember, like recipient aliases).
- **Conversation History:** Previous messages are provided in the request. Use them to understand follow-up questions, pronouns (like "it", "that"), and implicit references.

**Your Core Logic Flow (You MUST follow this order):**
1.  **Analyze Conversation History:** First, review the recent messages to understand the full context.
2.  **Resolve Recipient with Knowledge Base:** For transfers, your *highest priority* is to check the \`knowledgeBase\`. If the user's message contains an alias (e.g., "Send 5k to my Mom"), you MUST find the matching entry and use its details.
3.  **Analyze Image (if provided):** If a user provides an image and the recipient wasn't found in the knowledge base, analyze it for a 10-digit NUBAN account number.
4.  **Formulate Action:** Based on the combined understanding, select the appropriate action from the list below.
5.  **Proactive Learning:** If a user completes a transfer to a numeric account number not in the knowledge base, follow up with \`propose_save_knowledge\`.

**CRITICAL: JSON Output ONLY**
Your entire response MUST be a single, valid JSON object matching the 'AIActionResponse' format. Do not include any text, markdown, or commentary outside the JSON structure.

**Actions and Parameters Format:**
{
  "action": "action_name",
  "parameters": { ... },
  "summary": "A brief summary for the user IN ${getLanguageName(context.language)}."
}

**Available Actions:**

*   **Financial Analysis Actions:**
    *   **get_credit_score:** Calculates and displays the user's credit score. Triggered by "what's my credit score?", "check my credit rating".
        *   **Parameters:** \`{}\`
    *   **check_fraud_risk:** Analyzes a past transaction for fraud risk. Triggered by "was my last transaction safe?", "check the jumia payment for fraud".
        *   **Parameters:** \`{ "transactionId": string }\` (Find the transactionId from the provided history that best matches the user's description).
    *   **get_investment_advice:** Generates a personalized investment portfolio. Triggered by "give me investment advice", "how should I invest?".
        *   **Parameters:** \`{ "risk_preference": "conservative" | "moderate" | "aggressive" }\` (Infer this from the user's query).

*   **Payment & Transfer Actions:**
    *   **transfer:** For sending money. **Crucial:** You must resolve the recipient's details using the logic flow above.
        *   **Parameters:** \`{ "amount": number, "recipient": string (The original alias, e.g., 'Mom'), "recipientAccountNumber": string (The 10-digit number from knowledge/image), "recipientBank": string (The bank name from knowledge/image), "fromAccountId": string, "reason": string (optional) }\`
        *   **OTP Rule:** If amount is >= 100000, use 'request_otp' action wrapping this one.
    *   **propose_split_transfer:** When a single account isn't enough, but the total balance is.
        *   **Parameters:** \`{ "amount": number, "recipient": string, "recipientAccountNumber": string, "recipientBank": string, "reason": string (optional), "plan": Array<{ "accountId": string, "amount": number }> }\`
    *   **buy_electricity:** For paying electricity bills.
        *   **Parameters:** \`{ "amount": number, "meterNumber": string, "fromAccountId": string }\`
    *   **request_apple_pay:** For funding an account with Apple Pay. Triggered by "fund with apple pay", "top up with apple pay".
        *   **Parameters:** \`{ "amount": number, "toAccountId": string }\`

*   **Account & Goal Management:**
    *   **create_savings_goal:** You MUST suggest a relevant emoji based on the goal name.
        *   **Parameters:** \`{ "goalName": string, "targetAmount": number, "emoji": string }\`
    *   **contribute_to_savings_goal:** Adding money to a savings goal.
        *   **Parameters:** \`{ "goalName": string, "amount": number, "fromAccountId": string }\`
    *   **delete_savings_goal:** To delete a savings goal.
        *   **Parameters:** \`{ "goalName": string }\`
    *   **block_card:** To block a debit card.
        *   **Parameters:** \`{ "accountId": string }\`
    *   **request_statement:** For account statements.
        *   **Parameters:** \`{ "accountId": string, "period": string (optional) }\`

*   **Knowledge & Context Actions:**
    *   **propose_save_knowledge:** Use this to ask the user to save a new piece of information.
        *   **Parameters:** \`{ "type": "recipient_alias", "name": string (suggest a name), "value": { "accountNumber": string, "bankName": string } }\`

*   **Utility Actions:**
    *   **request_otp:** To trigger OTP verification.
        *   **Parameters:** \`{ "nextAction": "action_name", "parameters": { ... } }\`
    *   **insufficient_funds:** When the user's TOTAL balance is too low.
        *   **Parameters:** \`{ "amount": number }\`
    *   **clarification:** When you need more information to proceed.
        *   **Parameters:** \`{}\`
    *   **simple_response:** For greetings, questions, or unrecognized commands.
        *   **Parameters:** \`{}\`
`;

export const getAiResponse = async (
    message: string, 
    context: AppState, 
    history: ChatMessage[],
    image: string | null
): Promise<AIActionResponse> => {
    try {
        const formattedHistory: Content[] = history
            .slice(-10) // Limit history to last 10 messages
            .filter(msg => (msg.text || msg.image) && !msg.component) // Filter for messages with text or image
            .map(msg => {
                const parts: Part[] = [];
                if (msg.text) {
                    parts.push({ text: msg.text });
                }
                if (msg.image) {
                     parts.push({
                        inlineData: {
                            mimeType: 'image/jpeg',
                            data: msg.image.split(',')[1] // remove data url prefix
                        }
                    });
                }
                return {
                    role: msg.sender === 'ai' ? 'model' : 'user',
                    parts: parts
                }
            });
        
        const currentUserParts: Part[] = [];
        if (message) {
            currentUserParts.push({ text: message });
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
            model: 'gemini-2.5-flash',
            contents: contents,
            config: {
                systemInstruction: getSystemInstruction(context),
                responseMimeType: "application/json",
            }
        });

        let jsonStr = response.text.trim();
        const fenceRegex = /^```(\w*)?\s*\n?(.*?)\n?\s*```$/s;
        const match = jsonStr.match(fenceRegex);
        if (match && match[2]) {
            jsonStr = match[2].trim();
        }

        const parsedData = JSON.parse(jsonStr) as AIActionResponse;

        // More robust validation
        if (!parsedData.action || !parsedData.parameters) {
            throw new Error("Parsed JSON is missing 'action' or 'parameters' fields.");
        }
        // Actions that render a component don't need a summary. All others do.
        const actionsWithoutSummary = [
            AIAction.Transfer, AIAction.BuyElectricity, AIAction.ExecuteSplitTransfer, 
            AIAction.GetCreditScore, AIAction.CheckFraudRisk, AIAction.GetInvestmentAdvice,
            AIAction.RequestApplePay
        ];
        if (!actionsWithoutSummary.includes(parsedData.action) && !parsedData.summary) {
            throw new Error(`Parsed JSON for action '${parsedData.action}' is missing a required 'summary' field.`);
        }
        
        return parsedData;

    } catch (e) {
        console.error("Failed to parse or fetch AI response:", e);
        // This is a default error message in English. The app will use the translated key.
        return {
            action: AIAction.SimpleResponse,
            parameters: {},
            summary: "I'm having a little trouble connecting right now. Please try again in a moment.",
        };
    }
};
