import { AppState, ActionUpdates, SavingsGoal, ChatMessage, Transaction } from '../types';

const createTransaction = (
    type: 'debit' | 'credit',
    amount: number,
    description: string,
    from?: string,
    to?: string
): Transaction => ({
    id: `txn_${Date.now()}_${Math.random()}`,
    type,
    amount,
    date: new Date().toISOString(),
    description,
    status: 'completed',
    from,
    to
});

export const executeCreateSavingsGoal = (params: any, state: AppState): ActionUpdates => {
    const { goalName, targetAmount, emoji } = params;

    // For simplicity, we'll add the goal to the first account.
    // A more complex implementation might ask the user where to "host" the goal.
    const hostAccount = state.accounts[0];
    if (!hostAccount) {
        return { message: { id: Date.now().toString(), sender: 'ai', text: "You need at least one account to create a savings goal." } };
    }

    const newGoal: SavingsGoal = {
        id: `goal_${Date.now()}`,
        name: goalName,
        emoji: emoji || '🎯',
        targetAmount,
        currentAmount: 0,
        createdAt: new Date().toISOString(),
        status: 'active'
    };
    
    const updatedAccounts = state.accounts.map(acc => {
        if (acc.id === hostAccount.id) {
            const existingGoals = acc.savingsGoals || [];
            return { ...acc, savingsGoals: [...existingGoals, newGoal] };
        }
        return acc;
    });

    return {
        accounts: updatedAccounts,
        // The summary is handled by App.tsx, so no message is needed here.
    };
};


export const executeContributeToSavingsGoal = (params: any, state: AppState): ActionUpdates => {
    const { goalName, amount, fromAccountId } = params;

    const fromAccount = state.accounts.find(a => a.id === fromAccountId);
    if (!fromAccount) {
        return { message: { id: Date.now().toString(), sender: 'ai', text: "Sorry, I couldn't find the account to contribute from." } };
    }

    if (fromAccount.balance < amount) {
        return { message: { id: Date.now().toString(), sender: 'ai', text: `You don't have enough funds in your ${fromAccount.name} account.` } };
    }
    
    let goalFound = false;
    let goalCompleted = false;
    let completionMessage: ChatMessage | null = null;

    let updatedAccounts = state.accounts.map(acc => {
        const goal = acc.savingsGoals?.find(g => g.name.toLowerCase() === goalName.toLowerCase() && g.status === 'active');
        if (goal) {
            goalFound = true;
            const newCurrentAmount = goal.currentAmount + amount;

            if (newCurrentAmount >= goal.targetAmount) {
                goalCompleted = true;
                goal.status = 'completed';
                goal.currentAmount = goal.targetAmount;
                // On completion, funds are moved back to the main balance of the host account
                acc.balance += goal.targetAmount;
                completionMessage = {
                    id: `${Date.now()}-goalcomplete`,
                    sender: 'ai',
                    text: `🎉 Congratulations! You've reached your "${goal.name}" goal! The full amount of ₦${goal.targetAmount.toLocaleString()} is now available in your ${acc.name} main balance.`
                };
            } else {
                goal.currentAmount = newCurrentAmount;
            }
        }
        return acc;
    });

    if (!goalFound) {
        return { message: { id: Date.now().toString(), sender: 'ai', text: `I couldn't find an active savings goal named "${goalName}".` } };
    }
    
    // Deduct the contribution from the source account unless the goal was just completed (funds are handled differently there)
    if (!goalCompleted) {
        updatedAccounts = updatedAccounts.map(acc => 
            acc.id === fromAccountId ? { ...acc, balance: acc.balance - amount } : acc
        );
    }

    const newTransaction = createTransaction('debit', amount, `Contribution to "${goalName}" goal`, fromAccount.name, `Savings Goal`);

    return {
        accounts: updatedAccounts,
        transactions: [newTransaction],
        message: completionMessage || undefined // Send completion message if it exists
    };
};

export const executeDeleteSavingsGoal = (params: any, state: AppState): ActionUpdates => {
    const { goalName } = params;
    let goalFound = false;
    let confirmationText = `I couldn't find an active savings goal named "${goalName}".`;
    let updatedAccounts = [...state.accounts];

    updatedAccounts = state.accounts.map(acc => {
        if (goalFound) return acc;

        const goalIndex = acc.savingsGoals?.findIndex(g => g.name.toLowerCase() === goalName.toLowerCase() && g.status === 'active');
        
        if (acc.savingsGoals && goalIndex !== undefined && goalIndex > -1) {
            goalFound = true;
            const goal = acc.savingsGoals[goalIndex];
            const remainingGoals = [...acc.savingsGoals];
            remainingGoals.splice(goalIndex, 1);
            
            confirmationText = `Okay, the savings goal "${goal.name}" has been deleted. The saved amount of ₦${goal.currentAmount.toLocaleString()} has been returned to your ${acc.name} account balance.`;

            return {
                ...acc,
                balance: acc.balance + goal.currentAmount, // Return the funds
                savingsGoals: remainingGoals
            };
        }
        return acc;
    });

    // The AI summary is sufficient for success, but we send a message on failure.
    if (!goalFound) {
        return {
             message: {
                id: `${Date.now()}-deletefail`,
                sender: 'ai',
                text: confirmationText,
            }
        }
    }
    
    return {
        accounts: updatedAccounts,
    };
};