import React, { useState, useMemo, useCallback, useEffect } from 'react';
import { Account, Transaction, ChatMessage, AIAction, AIActionResponse, ActionUpdates, OtpDetails, KnowledgeBase, KnowledgeItem, ApplePayDetails, Language } from './types';
import { INITIAL_ACCOUNTS, INITIAL_TRANSACTIONS, INITIAL_KNOWLEDGE_BASE } from './constants';
import Header from './components/Header';
import TotalBalance from './components/TotalBalance';
import AccountList from './components/AccountList';
import AiChat from './components/AiChat';
import LinkAccountModal from './components/LinkAccountModal';
import OtpModal from './components/OtpModal';
import { getAiResponse } from './services/geminiService';
import { actionRegistry } from './actions/actionRegistry';
import { executeSimpleResponse } from './actions/generalActions';
import SavingsGoalsList from './components/SavingsGoalsList';
import SettingsModal from './components/SettingsModal';
import CameraModal from './components/CameraModal';
import ApplePayModal from './components/ApplePayModal';
import { LockClosedIcon } from './components/icons';
import { useTheme } from './lib/themeContext';
import { useTranslation } from './lib/i18n';

const App: React.FC = () => {
    const { isDarkMode } = useTheme();
    const { t, language, setLanguage } = useTranslation();

    const [accounts, setAccounts] = useState<Account[]>(INITIAL_ACCOUNTS);
    const [transactions, setTransactions] = useState<Transaction[]>(INITIAL_TRANSACTIONS);
    const [knowledgeBase, setKnowledgeBase] = useState<KnowledgeBase>(INITIAL_KNOWLEDGE_BASE);
    const [messages, setMessages] = useState<ChatMessage[]>([
        {
            id: 'init1',
            sender: 'ai',
            text: t('initialGreeting'),
            actionsEnabled: true,
        },
    ]);
    const [balancesVisible, setBalancesVisible] = useState<boolean>(true);
    const [isPanelOpen, setIsPanelOpen] = useState<boolean>(true);
    const [isLinkingAccount, setIsLinkingAccount] = useState<boolean>(false);
    const [isOtpModalOpen, setIsOtpModalOpen] = useState<boolean>(false);
    const [otpDetails, setOtpDetails] = useState<OtpDetails | null>(null);
    const [isLoading, setIsLoading] = useState<boolean>(false);
    const [isSettingsOpen, setIsSettingsOpen] = useState<boolean>(false);
    const [prefilledCommand, setPrefilledCommand] = useState<string>('');
    const [isCameraOpen, setIsCameraOpen] = useState<boolean>(false);
    const [attachedImage, setAttachedImage] = useState<string | null>(null);
    const [isApplePayOpen, setIsApplePayOpen] = useState<boolean>(false);
    const [applePayDetails, setApplePayDetails] = useState<ApplePayDetails | null>(null);

    const totalBalance = useMemo(() => accounts.reduce((sum, acc) => sum + acc.balance, 0), [accounts]);

    const processAction = useCallback((updates: ActionUpdates) => {
        if (updates.accounts) setAccounts(updates.accounts);
        if (updates.transactions) setTransactions(t => [...t, ...updates.transactions!]);
        if (updates.message) setMessages(m => [...m, { ...updates.message!, actionsEnabled: true }]);
        if (updates.knowledgeBase) setKnowledgeBase(updates.knowledgeBase);
    }, []);

    const handleSendMessage = useCallback(async (text: string, image: string | null) => {
        const userMessage: ChatMessage = { id: Date.now().toString(), sender: 'user', text, image, actionsEnabled: true };
        setMessages(m => [...m, userMessage]);
        setIsLoading(true);
        setAttachedImage(null); // Clear attachment after sending
        let aiResponse: AIActionResponse | null = null;

        try {
            const aiContext = {
                accounts,
                transactions,
                totalBalance,
                balancesVisible,
                knowledgeBase,
                language,
            };
            aiResponse = await getAiResponse(text, aiContext, messages, image);

            const handleProposal = (
                proposalResponse: AIActionResponse,
                confirmAction: AIAction,
                confirmTextKey: string,
                cancelTextKey: string
            ) => {
                 setIsLoading(false);
                const messageId = `${Date.now()}-proposal`;
                
                const handleConfirm = () => {
                    setMessages(m => m.map(msg => msg.id === messageId ? {...msg, actionsEnabled: false, text: `${msg.text}\n\n*${t(confirmTextKey)}*`} : msg));

                    const { amount } = proposalResponse.parameters;
                    if (confirmAction === AIAction.ExecuteSplitTransfer && amount >= 100000) {
                        setOtpDetails({
                            action: confirmAction,
                            parameters: proposalResponse.parameters,
                            summary: `For your security, please verify this split transfer of ₦${amount.toLocaleString()}.`
                        });
                        setIsOtpModalOpen(true);
                    } else {
                        const executor = actionRegistry.get(confirmAction)!;
                        const currentState = { accounts, transactions, balancesVisible, totalBalance, knowledgeBase, language };
                        const updates = executor(proposalResponse.parameters, currentState);
                        processAction(updates);
                         if(confirmAction === AIAction.SaveKnowledge) {
                            const successMessage: ChatMessage = { id: `${Date.now()}-save-success`, sender: 'ai', text: t('knowledgeSaved') };
                            setMessages(m => [...m, successMessage]);
                        }
                    }
                };

                const handleCancel = () => {
                     setMessages(m => m.map(msg => msg.id === messageId ? {...msg, actionsEnabled: false, text: `${msg.text}\n\n*${t(cancelTextKey)}*`} : msg));
                     const cancelMessage: ChatMessage = { id: `${Date.now()}-cancel`, sender: 'ai', text: t('actionCancelled') };
                     setMessages(m => [...m, cancelMessage]);
                };

                const proposalMessage: ChatMessage = {
                    id: messageId,
                    sender: 'ai',
                    text: proposalResponse.summary,
                    actions: [
                        { text: t('yesPlease'), onClick: handleConfirm },
                        { text: t('noThanks'), onClick: handleCancel },
                    ],
                    actionsEnabled: true,
                };
                setMessages(m => [...m, proposalMessage]);
            };

            if (aiResponse.action === AIAction.ProposeSplitTransfer) {
                handleProposal(aiResponse, AIAction.ExecuteSplitTransfer, 'proceeded', 'cancelled');
            } else if (aiResponse.action === AIAction.ProposeSaveKnowledge) {
                handleProposal(aiResponse, AIAction.SaveKnowledge, "approvedSave", "choseNotToSave");
            } else {
                if (aiResponse.summary) {
                    const summaryMessage: ChatMessage = {
                        id: `${Date.now()}-summary`,
                        sender: 'ai',
                        text: aiResponse.summary,
                        actionsEnabled: true,
                    };
                    setMessages(m => [...m, summaryMessage]);
                }

                if (aiResponse.action === AIAction.RequestOtp) {
                    setOtpDetails({
                        action: aiResponse.parameters.nextAction,
                        parameters: aiResponse.parameters.parameters,
                        summary: aiResponse.summary
                    });
                    setIsOtpModalOpen(true);
                } else if (aiResponse.action === AIAction.RequestApplePay) {
                    setApplePayDetails(aiResponse.parameters);
                    setIsApplePayOpen(true);
                }
                else {
                    const executor = actionRegistry.get(aiResponse.action) || executeSimpleResponse;
                    const currentState = { accounts, transactions, balancesVisible, totalBalance, knowledgeBase, language };
                    const updates = executor(aiResponse.parameters, currentState);
                    processAction(updates);
                }
            }
        } catch (error) {
            console.error("Error processing AI response:", error);
            const errorMessage: ChatMessage = {
                id: `${Date.now()}-error`,
                sender: 'ai',
                text: t('errorContactingAI'),
            };
            setMessages(m => [...m, errorMessage]);
        } finally {
            if (aiResponse?.action !== AIAction.ProposeSplitTransfer && aiResponse?.action !== AIAction.ProposeSaveKnowledge) {
                setIsLoading(false);
            }
        }
    }, [messages, accounts, transactions, totalBalance, balancesVisible, knowledgeBase, processAction, language, t]);
    
    const handleOtpVerification = useCallback((otp: string) => {
        if (!otpDetails || otp !== '123456') { // Simulate correct OTP
             const errorMessage: ChatMessage = {
                id: `${Date.now()}-otperror`,
                sender: 'ai',
                text: t('incorrectOTP'),
            };
            setMessages(m => [...m, errorMessage]);
            return;
        }
        
        setIsLoading(true);
        setIsOtpModalOpen(false);
        
        setTimeout(() => {
            const executor = actionRegistry.get(otpDetails.action);
            if (executor) {
                const currentState = { accounts, transactions, balancesVisible, totalBalance, knowledgeBase, language };
                const updates = executor(otpDetails.parameters, currentState);
                processAction(updates);
            }
            setOtpDetails(null);
            setIsLoading(false);
        }, 1000);

    }, [otpDetails, accounts, transactions, balancesVisible, totalBalance, knowledgeBase, processAction, language, t]);
    
    const handleLinkAccount = (bank: { name: string, logo: string, brandColor: string }) => {
        const newAccount: Account = {
            id: `${bank.name.toLowerCase().replace(/\s/g, '')}${Date.now()}`,
            name: bank.name,
            logo: bank.logo,
            brandColor: bank.brandColor,
            balance: Math.floor(Math.random() * 200000) + 50000,
            type: 'Savings',
            accountName: 'Babatunde Adebayo',
            accountNumber: Math.floor(1000000000 + Math.random() * 9000000000).toString(),
            cardNumber: `**** **** **** ${Math.floor(1000 + Math.random() * 9000)}`,
            cardStatus: 'active'
        };
        setAccounts(currentAccounts => [...currentAccounts, newAccount]);
        setIsLinkingAccount(false);
        const successMessage: ChatMessage = {
            id: `${Date.now()}-link`,
            sender: 'ai',
            text: t('accountLinked', { bankName: bank.name }),
        };
        setMessages(m => [...m, successMessage]);
    };

    const handleUseCommand = useCallback((command: string) => {
        setPrefilledCommand(command);
        setIsSettingsOpen(false);
    }, []);

    const handlePrefillConsumed = useCallback(() => {
        setPrefilledCommand('');
    }, []);
    
    const handleDeleteKnowledgeItem = useCallback((itemId: string) => {
        const executor = actionRegistry.get(AIAction.DeleteKnowledge)!;
        const currentState = { accounts, transactions, balancesVisible, totalBalance, knowledgeBase, language };
        const updates = executor({ itemId }, currentState);
        processAction(updates);
    }, [accounts, transactions, totalBalance, balancesVisible, knowledgeBase, processAction, language]);

    const handleImageCapture = (imageData: string) => {
        setAttachedImage(imageData);
        setIsCameraOpen(false);
    };
    
    const handleApplePaySuccess = useCallback((details: ApplePayDetails) => {
        setIsApplePayOpen(false);
        setApplePayDetails(null);

        const updatedAccounts = accounts.map(acc => 
            acc.id === details.toAccountId ? { ...acc, balance: acc.balance + details.amount } : acc
        );
        setAccounts(updatedAccounts);

        const targetAccount = accounts.find(acc => acc.id === details.toAccountId);
        const newTransaction: Transaction = {
            id: `txn_${Date.now()}`,
            type: 'credit',
            amount: details.amount,
            date: new Date().toISOString(),
            description: `Apple Pay Top-Up`,
            status: 'completed',
            to: targetAccount?.name || 'Unknown Account'
        };
        setTransactions(t => [...t, newTransaction]);
        
        const successMessage: ChatMessage = {
            id: `${Date.now()}-applepay-success`,
            sender: 'ai',
            text: t('applePaySuccess', { amount: details.amount.toLocaleString(), accountName: targetAccount?.name || '' })
        };
        setMessages(m => [...m, successMessage]);

    }, [accounts, t]);

    return (
        <div className="app-container">
            <div className="app-content animate-fade-in">
                <div className="flex-shrink-0 z-20">
                    <Header 
                        isPanelOpen={isPanelOpen} 
                        togglePanel={() => setIsPanelOpen(!isPanelOpen)} 
                        onOpenSettings={() => setIsSettingsOpen(true)}
                    />
                <div className={`transition-smooth ${isPanelOpen ? 'max-h-[80vh] animate-slide-down' : 'max-h-0 opacity-0'} overflow-y-auto no-scrollbar`}>
                        <div className="p-4">
                            <TotalBalance
                                balance={totalBalance}
                                isVisible={balancesVisible}
                                toggleVisibility={() => setBalancesVisible(!balancesVisible)}
                            />
                            <SavingsGoalsList accounts={accounts} />
                            <AccountList
                                accounts={accounts}
                                isVisible={balancesVisible}
                                onLinkNewAccount={() => setIsLinkingAccount(true)}
                            />
                        </div>
                    </div>
                </div>

                <main className="flex-grow flex flex-col overflow-hidden">
                    <AiChat
                        messages={messages}
                        onSendMessage={handleSendMessage}
                        isLoading={isLoading}
                        prefilledCommand={prefilledCommand}
                        onPrefillConsumed={handlePrefillConsumed}
                        onOpenCamera={() => setIsCameraOpen(true)}
                        attachedImage={attachedImage}
                        onRemoveAttachment={() => setAttachedImage(null)}
                    />
                </main>

                <footer className="flex-shrink-0 p-2 text-center">
                    <div className="flex items-center justify-center space-x-2 text-xs text-gray-500">
                        <LockClosedIcon className="w-3 h-3"/>
                        <span>{t('securedBy')}</span>
                    </div>
                </footer>

                {isLinkingAccount && (
                    <LinkAccountModal
                        onClose={() => setIsLinkingAccount(false)}
                        onLinkSuccess={handleLinkAccount}
                    />
                )}
                
                {isOtpModalOpen && otpDetails && (
                    <OtpModal
                        onClose={() => {
                            setIsOtpModalOpen(false);
                            setOtpDetails(null);
                            const cancelMessage: ChatMessage = { id: `${Date.now()}-cancel`, sender: 'ai', text: t('transactionCancelled') };
                            setMessages(m => [...m, cancelMessage]);
                        }}
                        onVerify={handleOtpVerification}
                    />
                )}

                {isSettingsOpen && (
                    <SettingsModal
                        onClose={() => setIsSettingsOpen(false)}
                        onUseCommand={handleUseCommand}
                        knowledgeBase={knowledgeBase}
                        onDeleteKnowledgeItem={handleDeleteKnowledgeItem}
                        currentLanguage={language}
                        onSetLanguage={setLanguage}
                    />
                )}

                {isCameraOpen && (
                    <CameraModal 
                        onClose={() => setIsCameraOpen(false)}
                        onCapture={handleImageCapture}
                    />
                )}

                {isApplePayOpen && applePayDetails && (
                    <ApplePayModal
                        details={applePayDetails}
                        onClose={() => setIsApplePayOpen(false)}
                        onSuccess={handleApplePaySuccess}
                    />
                )}
            </div>
        </div>
    );
};

export default App;