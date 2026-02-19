import React, { useState } from 'react';
import { TokenDetails } from '../types';
import { ShareIcon, DownloadIcon, CheckIcon } from './icons';
import { useTranslation } from '../lib/i18n';

interface TokenReceiptProps {
    details: TokenDetails;
}

const TokenReceipt: React.FC<TokenReceiptProps> = ({ details }) => {
    const { t } = useTranslation();
    const formatter = new Intl.NumberFormat('en-NG', { style: 'currency', currency: 'NGN' });
    const [copied, setCopied] = useState(false);

    const handleCopy = () => {
        navigator.clipboard.writeText(details.token.replace(/\s/g, ''));
        setCopied(true);
        setTimeout(() => setCopied(false), 2000);
    };

    return (
        <div className="p-4 bg-black/20 backdrop-blur-lg rounded-2xl w-full max-w-sm border border-white/10">
            <div className="text-center pb-4 border-b border-white/10">
                <p className="text-sm text-green-300 font-semibold tracking-wider">{t('tokenPurchased')}</p>
                <p className="text-4xl font-bold text-transparent bg-clip-text bg-gradient-to-r from-green-300 to-cyan-300 mt-1">
                    {formatter.format(details.amount)}
                </p>
            </div>
            <div className="py-4 space-y-3 text-sm">
                <div className="flex justify-between">
                    <span className="text-gray-400">{t('meterNumber')}</span>
                    <span className="font-medium text-gray-200">{details.meterNumber}</span>
                </div>
                <div className="flex justify-between">
                    <span className="text-gray-400">{t('transactionId')}</span>
                    <span className="font-mono text-xs text-gray-300">{details.transactionId}</span>
                </div>
            </div>
            <div className="py-3">
                 <p className="text-center text-sm text-gray-400 mb-2">{t('yourToken')}</p>
                 <div className="bg-black/20 rounded-lg p-3 text-center border border-white/10">
                    <p className="text-xl font-mono tracking-widest text-cyan-300">{details.token}</p>
                 </div>
                 <button onClick={handleCopy} className="w-full mt-2 text-sm text-cyan-400 hover:text-cyan-300 flex items-center justify-center space-x-2">
                    {copied ? <CheckIcon className="w-4 h-4" /> : null}
                    <span>{copied ? t('copied') : t('copyToClipboard')}</span>
                </button>
            </div>
            <div className="flex pt-4 border-t border-white/10 space-x-3">
                <button className="flex-1 flex items-center justify-center space-x-2 text-sm py-2 bg-white/5 hover:bg-white/10 rounded-lg transition-colors">
                    <ShareIcon className="w-4 h-4" />
                    <span>{t('share')}</span>
                </button>
                <button className="flex-1 flex items-center justify-center space-x-2 text-sm py-2 bg-white/5 hover:bg-white/10 rounded-lg transition-colors">
                    <DownloadIcon className="w-4 h-4" />
                    <span>{t('download')}</span>
                </button>
            </div>
        </div>
    );
};

export default TokenReceipt;
