
import { AIAction, ActionExecutor } from '../types';
import { executeTransfer, executeBuyElectricity, executeSplitTransfer } from './paymentActions';
import { executeBlockCard, executeRequestStatement } from './accountActions';
import { executeSimpleResponse, executeInsufficientFunds, executeClarification } from './generalActions';
import { executeCreateSavingsGoal, executeContributeToSavingsGoal, executeDeleteSavingsGoal } from './goalActions';
import { executeSaveKnowledge, executeDeleteKnowledge } from './knowledgeActions';
import { executeGetCreditScore, executeCheckFraudRisk, executeGetInvestmentAdvice } from './analysisActions';

export const actionRegistry = new Map<AIAction, ActionExecutor>([
    [AIAction.Transfer, executeTransfer],
    [AIAction.BuyElectricity, executeBuyElectricity],
    [AIAction.BlockCard, executeBlockCard],
    [AIAction.RequestStatement, executeRequestStatement],
    [AIAction.SimpleResponse, executeSimpleResponse],
    [AIAction.InsufficientFunds, executeInsufficientFunds],
    [AIAction.Clarification, executeClarification],
    [AIAction.ExecuteSplitTransfer, executeSplitTransfer],
    [AIAction.CreateSavingsGoal, executeCreateSavingsGoal],
    [AIAction.ContributeToSavingsGoal, executeContributeToSavingsGoal],
    [AIAction.DeleteSavingsGoal, executeDeleteSavingsGoal],
    [AIAction.SaveKnowledge, executeSaveKnowledge],
    [AIAction.DeleteKnowledge, executeDeleteKnowledge],
    // Enterprise Actions
    [AIAction.GetCreditScore, executeGetCreditScore],
    [AIAction.CheckFraudRisk, executeCheckFraudRisk],
    [AIAction.GetInvestmentAdvice, executeGetInvestmentAdvice],
    // This action just triggers the modal in App.tsx, so it can use a simple executor.
    [AIAction.RequestApplePay, executeSimpleResponse],
]);
