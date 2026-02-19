

import { AppState, ActionUpdates, ChatMessage } from '../types';

export const executeBlockCard = (params: any, state: AppState): ActionUpdates => {
    const { accountId } = params;
    
    const updatedAccounts = state.accounts.map(acc => {
        if (acc.id === accountId) {
            return { ...acc, cardStatus: 'blocked' as const };
        }
        return acc;
    });

    const targetAccount = state.accounts.find(acc => acc.id === accountId);

    const confirmationMessage: ChatMessage = {
        id: `${Date.now()}-block`,
        sender: 'ai',
        text: `Done. Your ${targetAccount?.name} card ending in ${targetAccount?.cardNumber?.slice(-4)} has been permanently blocked.`
    };

    return {
        accounts: updatedAccounts,
        message: confirmationMessage
    };
};

export const executeRequestStatement = (params: any, state: AppState): ActionUpdates => {
    const { accountId, period } = params;
    const targetAccount = state.accounts.find(acc => acc.id === accountId);
    
    const statementMessage: ChatMessage = {
        id: `${Date.now()}-statement`,
        sender: 'ai',
        text: `Your ${targetAccount?.name} account statement ${period ? `for ${period}` : ''} has been generated and sent to your registered email address.`
    };

    return {
        message: statementMessage
    };
};
