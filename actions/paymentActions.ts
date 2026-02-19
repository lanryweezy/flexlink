import React from 'react';
import { AppState, ActionUpdates, Transaction, ReceiptDetails, TokenDetails, ChatMessage } from '../types';
import ChatReceipt from '../components/ChatReceipt';
import TokenReceipt from '../components/TokenReceipt';

const createTransaction = (
    type: 'debit' | 'credit',
    amount: number,
    description: string,
    from?: string,
    to?: string,
    fee?: number,
): Transaction => ({
    id: `txn_${Date.now()}_${Math.random()}`,
    type,
    amount,
    fee,
    date: new Date().toISOString(),
    description,
    status: 'completed',
    from,
    to
});

export const executeTransfer = (params: any, state: AppState): ActionUpdates => {
    const { amount, recipient, fromAccountId, reason, recipientAccountNumber, recipientBank } = params;
    const fromAccount = state.accounts.find(a => a.id === fromAccountId);

    if (!fromAccount) {
        return { message: { id: Date.now().toString(), sender: 'ai', text: "Sorry, I couldn't find the account to transfer from." } };
    }

    const totalDeduction = amount;

    if (fromAccount.balance < totalDeduction) {
         return { message: { id: Date.now().toString(), sender: 'ai', text: `Insufficient funds in your ${fromAccount.name} account.` } };
    }

    const updatedAccounts = state.accounts.map(acc => 
        acc.id === fromAccountId ? { ...acc, balance: acc.balance - totalDeduction } : acc
    );

    const transactionDescription = `Transfer to ${recipient}${recipientAccountNumber ? ` (${recipientAccountNumber})` : ''}${reason ? ` - ${reason}` : ''}`;
    const newTransaction = createTransaction('debit', amount, transactionDescription, fromAccount.name, recipientAccountNumber || recipient);


    const transferReceipt: ReceiptDetails = {
        type: 'transfer',
        amount,
        recipient, // This is the alias/name for display, e.g., "Mom"
        recipientAccountNumber,
        recipientBank,
        senderAccount: fromAccount.name,
        transactionId: newTransaction.id,
        date: newTransaction.date
    };

    const receiptMessage: ChatMessage = {
        id: `${Date.now()}-receipt`,
        sender: 'ai',
        component: React.createElement(ChatReceipt, { details: transferReceipt })
    };

    return {
        accounts: updatedAccounts,
        transactions: [newTransaction],
        message: receiptMessage
    };
};

export const executeSplitTransfer = (params: any, state: AppState): ActionUpdates => {
    const { amount, recipient, reason, plan, recipientAccountNumber, recipientBank } = params as {
        amount: number;
        recipient: string;
        reason?: string;
        plan: { accountId: string; amount: number }[];
        recipientAccountNumber?: string;
        recipientBank?: string;
    };
    
    const accountsById = new Map(state.accounts.map(acc => [acc.id, acc]));
    const newTransactions: Transaction[] = [];
    let updatedAccounts = [...state.accounts];

    const transactionDescription = `Split transfer to ${recipient}${recipientAccountNumber ? ` (${recipientAccountNumber})` : ''}${reason ? ` - ${reason}` : ''}`;

    for (const step of plan) {
        const account = accountsById.get(step.accountId);
        let deduction = step.amount;
        
        if (!account || account.balance < deduction) {
            return { message: { id: Date.now().toString(), sender: 'ai', text: `Sorry, something went wrong with the transfer from ${account?.name || 'an account'}. Transaction cancelled.` } };
        }
        
        updatedAccounts = updatedAccounts.map(acc => 
            acc.id === step.accountId ? { ...acc, balance: acc.balance - deduction } : acc
        );

        newTransactions.push(createTransaction(
            'debit',
            step.amount,
            transactionDescription,
            account.name,
            recipientAccountNumber || recipient
        ));
    }
    
    const splitReceipt: ReceiptDetails = {
        type: 'split_transfer',
        amount,
        recipient,
        recipientAccountNumber,
        recipientBank,
        senderAccount: "Multiple Accounts",
        transactionId: `split_txn_${Date.now()}`,
        date: new Date().toISOString(),
        plan: plan.map(p => ({...p, accountName: accountsById.get(p.accountId)?.name || 'Unknown'}))
    };

    const receiptMessage: ChatMessage = {
        id: `${Date.now()}-receipt`,
        sender: 'ai',
        component: React.createElement(ChatReceipt, { details: splitReceipt })
    };

    return {
        accounts: updatedAccounts,
        transactions: newTransactions,
        message: receiptMessage
    };
};

export const executeBuyElectricity = (params: any, state: AppState): ActionUpdates => {
    const { amount, meterNumber, fromAccountId } = params;
    const fromAccount = state.accounts.find(a => a.id === fromAccountId);

     if (!fromAccount) {
        return { message: { id: Date.now().toString(), sender: 'ai', text: "Sorry, I couldn't find the account to pay from." } };
    }
    
    const fee = 100; // Standard N100 fee for bill payments
    const totalDeduction = amount + fee;

    if (fromAccount.balance < totalDeduction) {
         return { message: { id: Date.now().toString(), sender: 'ai', text: `Insufficient funds in your ${fromAccount.name} account.` } };
    }

    const updatedAccounts = state.accounts.map(acc => 
        acc.id === fromAccountId ? { ...acc, balance: acc.balance - totalDeduction } : acc
    );

    const newTransaction = createTransaction('debit', amount, `Electricity for ${meterNumber}`, fromAccount.name, undefined, fee);
    
    const generatedToken = `${Math.floor(1000 + Math.random() * 9000)} ${Math.floor(1000 + Math.random() * 9000)} ${Math.floor(1000 + Math.random() * 9000)} ${Math.floor(1000 + Math.random() * 9000)} ${Math.floor(1000 + Math.random() * 9000)}`;

    const tokenReceipt: TokenDetails = {
        type: 'electricity',
        amount,
        meterNumber,
        token: generatedToken,
        transactionId: newTransaction.id,
        date: newTransaction.date
    };
    
    const tokenMessage: ChatMessage = {
        id: `${Date.now()}-token`,
        sender: 'ai',
        component: React.createElement(TokenReceipt, { details: tokenReceipt })
    };

    return {
        accounts: updatedAccounts,
        transactions: [newTransaction],
        message: tokenMessage
    };
};