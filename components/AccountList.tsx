import React, { useState } from 'react';
import { Account } from '../types';
import { PlusCircleIcon, CopyIcon, CheckIcon, VerifiedIcon } from './icons';
import { useTranslation } from '../lib/i18n';

interface AccountListProps {
    accounts: Account[];
    isVisible: boolean;
    onLinkNewAccount: () => void;
}

const AccountItem: React.FC<{
    account: Account;
    isVisible: boolean;
}> = ({ account, isVisible }) => {
    const { t } = useTranslation();
    const [showDetails, setShowDetails] = useState(false);
    const [copied, setCopied] = useState(false);
    const formatter = new Intl.NumberFormat('en-NG', { style: 'currency', currency: 'NGN', minimumFractionDigits: 2 });

    const handleCopy = (e: React.MouseEvent) => {
        e.stopPropagation(); // Prevent the view from toggling if user clicks the button
        const textToCopy = `Bank: ${account.name}\nAccount Name: ${account.accountName}\nAccount Number: ${account.accountNumber}`;
        navigator.clipboard.writeText(textToCopy);
        setCopied(true);
        setTimeout(() => setCopied(false), 2000);
    };

    return (
        <div className="bg-white/5 backdrop-blur-md rounded-2xl border border-white/10 transition-all duration-300 hover:border-cyan-400/50">
            <button onClick={() => setShowDetails(!showDetails)} className="w-full flex items-center justify-between p-3 text-left min-h-[72px]">
                <div className="flex items-center space-x-4">
                     <div className="relative">
                        <div className="w-12 h-12 rounded-full flex items-center justify-center p-1 bg-white shadow-lg">
                            <img src={account.logo} alt={`${account.name} logo`} className="h-full w-full object-contain" />
                        </div>
                        <VerifiedIcon className="w-5 h-5 text-cyan-300 absolute -bottom-1 -right-1" />
                    </div>
                    <div>
                        <p className="font-semibold text-white">{account.name}</p>
                        <p className="text-xs text-gray-300/70">{!showDetails ? account.type : t('accountDetails')}</p>
                    </div>
                </div>
                
                {!showDetails ? (
                    <div className="text-right">
                        <p className="font-mono text-sm text-gray-200">
                            {isVisible ? formatter.format(account.balance) : '******'}
                        </p>
                    </div>
                ) : (
                     <div className="text-right">
                        <p className="font-semibold text-sm text-white">{account.accountName}</p>
                        <div className="flex items-center justify-end space-x-2">
                            <span className="font-mono text-xs text-gray-400">{account.accountNumber}</span>
                            <button onClick={handleCopy} className="text-gray-400 hover:text-white" title={t('copyDetails')}>
                                {copied ? <CheckIcon className="w-4 h-4 text-cyan-400" /> : <CopyIcon className="w-4 h-4" />}
                            </button>
                        </div>
                    </div>
                )}
            </button>
        </div>
    );
};

const AccountList: React.FC<AccountListProps> = ({ accounts, isVisible, onLinkNewAccount }) => {
    const { t } = useTranslation();
    return (
        <div className="mt-4">
            <div className="space-y-3">
                {accounts.map(account => (
                    <AccountItem
                        key={account.id}
                        account={account}
                        isVisible={isVisible}
                    />
                ))}
            </div>
            <button
                onClick={onLinkNewAccount}
                className="w-full mt-4 flex items-center justify-center space-x-2 py-3 text-sm font-semibold text-cyan-300 bg-gradient-to-r from-cyan-500/20 to-blue-500/20 rounded-xl border border-white/10 hover:from-cyan-500/30 hover:to-blue-500/30 hover:shadow-lg hover:shadow-cyan-500/10 transition-all"
            >
                <PlusCircleIcon className="w-5 h-5" />
                <span>{t('linkNewAccount')}</span>
            </button>
        </div>
    );
};

export default AccountList;
