import React from 'react';
import { EyeIcon, EyeOffIcon } from './icons';
import { useTranslation } from '../lib/i18n';

interface TotalBalanceProps {
    balance: number;
    isVisible: boolean;
    toggleVisibility: () => void;
}

const TotalBalance: React.FC<TotalBalanceProps> = ({ balance, isVisible, toggleVisibility }) => {
    const { t } = useTranslation();
    const formatter = new Intl.NumberFormat('en-NG', { style: 'currency', currency: 'NGN' });

    return (
        <div className="text-center">
            <div className="flex items-center justify-center space-x-2">
                <p className="text-sm text-gray-300/80 uppercase tracking-widest">{t('totalBalance')}</p>
                <button onClick={toggleVisibility} className="text-gray-400 hover:text-white transition-colors">
                    {isVisible ? <EyeOffIcon className="w-5 h-5" /> : <EyeIcon className="w-5 h-5" />}
                </button>
            </div>
            <p className="text-5xl font-bold mt-2 text-transparent bg-clip-text bg-gradient-to-r from-cyan-300 to-blue-400 tracking-tight">
                {isVisible ? formatter.format(balance) : '******'}
            </p>
        </div>
    );
};

export default TotalBalance;
