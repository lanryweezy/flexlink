import React, { useState, useEffect } from 'react';
import { ApplePayDetails } from '../types';
import { XMarkIcon, FingerPrintIcon, CheckIcon } from './icons';
import { useTranslation } from '../lib/i18n';
import { formatCurrency } from '../lib/utils';

interface ApplePayModalProps {
    details: ApplePayDetails;
    onClose: () => void;
    onSuccess: (details: ApplePayDetails) => void;
}

const ApplePayModal: React.FC<ApplePayModalProps> = ({ details, onClose, onSuccess }) => {
    const { t } = useTranslation();
    const [status, setStatus] = useState<'idle' | 'processing' | 'success'>('idle');

    const handlePayment = () => {
        setStatus('processing');
        setTimeout(() => {
            setStatus('success');
            setTimeout(() => {
                onSuccess(details);
            }, 1000);
        }, 1500);
    };

    return (
        <div className="fixed inset-0 bg-black/80 backdrop-blur-lg flex justify-center items-end z-50 animate-fade-in">
            <div className="bg-gray-800/80 backdrop-blur-2xl border-t border-white/10 rounded-t-2xl w-full max-w-sm animate-slide-up p-6">
                <div className="flex justify-end">
                     <button onClick={onClose} className="p-1 rounded-full text-gray-500 hover:bg-white/10 hover:text-white transition-colors">
                        <XMarkIcon className="w-5 h-5" />
                    </button>
                </div>

                <div className="text-center mt-2">
                    <h2 className="text-2xl font-bold text-white">{t('applePayTitle')}</h2>
                    <p className="text-gray-400">{t('applePaySubtitle')}</p>
                </div>
                
                <div className="my-8 py-4 border-y border-white/10 flex justify-between items-center">
                    <span className="text-gray-300">{t('amount')}</span>
                    <span className="text-xl font-semibold text-white">{formatCurrency(details.amount)}</span>
                </div>

                <div className="flex flex-col items-center">
                    {status === 'idle' && (
                         <button onClick={handlePayment} className="flex items-center space-x-3 px-6 py-3 bg-white text-black rounded-lg font-semibold text-lg hover:bg-gray-200 transition-colors">
                            <FingerPrintIcon className="w-7 h-7" />
                            <span>{t('payWithTouchID')}</span>
                        </button>
                    )}
                    {status === 'processing' && (
                        <div className="flex flex-col items-center space-y-3">
                            <div className="relative w-16 h-16">
                                <div className="w-16 h-16 border-4 border-blue-500 rounded-full animate-ping absolute opacity-50"></div>
                                <FingerPrintIcon className="w-16 h-16 text-blue-400" />
                            </div>
                            <p className="text-blue-300">{t('processing')}</p>
                        </div>
                    )}
                     {status === 'success' && (
                        <div className="flex flex-col items-center space-y-3">
                            <div className="w-16 h-16 bg-green-500 rounded-full flex items-center justify-center">
                               <CheckIcon className="w-10 h-10 text-white" />
                            </div>
                            <p className="text-green-300">{t('paymentSuccessful')}</p>
                        </div>
                    )}
                </div>

            </div>
             <style dangerouslySetInnerHTML={{__html: `
                @keyframes slide-up { from { transform: translateY(100%); } to { transform: translateY(0); } }
                @keyframes fade-in { from { opacity: 0; } to { opacity: 1; } }
                .animate-slide-up { animation: slide-up 0.3s ease-out; }
                .animate-fade-in { animation: fade-in 0.3s ease-out; }
            `}} />
        </div>
    );
};

export default ApplePayModal;