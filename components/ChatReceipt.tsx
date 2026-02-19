import React from 'react';
import { ReceiptDetails } from '../types';
import { ShareIcon, DownloadIcon } from './icons';
import { useTranslation } from '../lib/i18n';

interface ChatReceiptProps {
    details: ReceiptDetails;
}

const ChatReceipt: React.FC<ChatReceiptProps> = ({ details }) => {
    const { t } = useTranslation();
    const formatter = new Intl.NumberFormat('en-NG', { style: 'currency', currency: 'NGN' });
    const date = new Date(details.date);
    const formattedDate = `${date.toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' })} at ${date.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit', hour12: true })}`;

    return (
        <div className="p-4 bg-black/20 backdrop-blur-lg rounded-2xl w-full max-w-sm border border-white/10">
            <div className="text-center pb-4 border-b border-white/10">
                <p className="text-sm text-green-300 font-semibold tracking-wider">{t('transferSuccessful')}</p>
                <p className="text-4xl font-bold text-transparent bg-clip-text bg-gradient-to-r from-green-300 to-cyan-300 mt-1">
                    {formatter.format(details.amount)}
                </p>
            </div>
            <div className="py-4 space-y-3 text-sm">
                <div className="flex justify-between">
                    <span className="text-gray-400">{t('recipient')}</span>
                    <span className="font-medium text-gray-200">{details.recipient}</span>
                </div>
                {details.type === 'split_transfer' && details.plan ? (
                    <div>
                        <span className="text-gray-400">{t('fromAccounts')}</span>
                        {details.plan.map(p => (
                            <div key={p.accountId} className="flex justify-between items-center ml-2 mt-1">
                                <span className="text-gray-300">{p.accountName}</span>
                                <span className="font-medium text-gray-200">{formatter.format(p.amount)}</span>
                            </div>
                        ))}
                    </div>
                ) : (
                    <div className="flex justify-between">
                        <span className="text-gray-400">{t('fromAccount')}</span>
                        <span className="font-medium text-gray-200">{details.senderAccount}</span>
                    </div>
                )}
                 <div className="flex justify-between">
                    <span className="text-gray-400">{t('transactionId')}</span>
                    <span className="font-mono text-xs text-gray-300">{details.transactionId}</span>
                </div>
                <div className="flex justify-between">
                    <span className="text-gray-400">{t('date')}</span>
                    <span className="font-medium text-gray-200">{formattedDate}</span>
                </div>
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

export default ChatReceipt;
