import { AppState, ActionUpdates, KnowledgeItem } from '../types';

export const executeSaveKnowledge = (params: any, state: AppState): ActionUpdates => {
    const { type, name, value } = params;

    const newKnowledgeItem: KnowledgeItem = {
        id: `knowledge_${Date.now()}`,
        type,
        name,
        value,
        createdAt: new Date().toISOString()
    };
    
    const updatedKnowledgeBase = [...state.knowledgeBase, newKnowledgeItem];

    // This action itself doesn't produce a message,
    // the app will show a confirmation after the fact.
    return {
        knowledgeBase: updatedKnowledgeBase,
    };
};

export const executeDeleteKnowledge = (params: any, state: AppState): ActionUpdates => {
    const { itemId } = params;

    const updatedKnowledgeBase = state.knowledgeBase.filter(item => item.id !== itemId);

    return {
        knowledgeBase: updatedKnowledgeBase,
    };
};
