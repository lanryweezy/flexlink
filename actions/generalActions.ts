import { AppState, ActionUpdates, ChatMessage } from '../types';

export const executeSimpleResponse = (params: any, state: AppState): ActionUpdates => {
    // This action's summary is already displayed by App.tsx. 
    // This executor just ensures the action handling flow completes without error.
    return {}; 
};

export const executeInsufficientFunds = (params: any, state: AppState): ActionUpdates => {
    // Similar to simple response, the AI summary already contains the necessary message.
    return {};
};

export const executeClarification = (params: any, state: AppState): ActionUpdates => {
    // The AI's summary should be a question asking for clarification.
    return {};
};
