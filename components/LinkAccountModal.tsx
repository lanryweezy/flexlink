import React, { useState, useMemo } from 'react';
import { ALL_NIGERIAN_BANKS } from '../constants';
import { XMarkIcon, SearchIcon } from './icons';
import { useTranslation } from '../lib/i18n';

interface LinkAccountModalProps {
    onClose: () => void;
    onLinkSuccess: (bank: Bank) => void;
}

type Bank = { name: string; logo: string; brandColor: string };

const LinkAccountModal: React.FC<LinkAccountModalProps> = ({ onClose, onLinkSuccess }) => {
    const { t } = useTranslation();
    const [step, setStep] = useState(1);
    const [searchTerm, setSearchTerm] = useState('');
    const [selectedBank, setSelectedBank] = useState<Bank | null>(null);
    const [isLinking, setIsLinking] = useState(false);

    const filteredBanks = useMemo(() => {
        if (!searchTerm) return ALL_NIGERIAN_BANKS;
        return ALL_NIGERIAN_BANKS.filter(bank =>
            bank.name.toLowerCase().includes(searchTerm.toLowerCase())
        );
    }, [searchTerm]);
    
    const handleSelectBank = (bank: Bank) => {
        setSelectedBank(bank);
        setStep(2);
    };

    const handleLink = (e: React.FormEvent) => {
        e.preventDefault();
        setIsLinking(true);
        setTimeout(() => {
            if (selectedBank) {
                onLinkSuccess(selectedBank);
            }
            setIsLinking(false);
            onClose();
        }, 2000);
    };

    return (
        <div className="fixed inset-0 bg-black bg-opacity-80 backdrop-blur-lg flex justify-center items-end sm:items-center z-50 animate-fade-in">
            <div className="bg-gray-900/50 backdrop-blur-2xl border border-white/10 rounded-t-2xl sm:rounded-2xl w-full max-w-md max-h-[90vh] flex flex-col animate-slide-up">
                <header className="flex items-center justify-between p-4 border-b border-white/10">
                    <h2 className="text-lg font-bold">
                        {step === 1 ? t('linkAccountTitle') : t('linkSpecificAccountTitle', { bankName: selectedBank?.name || '' })}
                    </h2>
                    <button onClick={onClose} className="p-1 rounded-full text-gray-400 hover:bg-white/10 hover:text-white transition-colors">
                        <XMarkIcon className="w-6 h-6" />
                    </button>
                </header>

                <div className="p-4 overflow-y-auto">
                    {step === 1 && (
                        <div>
                            <div className="relative mb-4">
                                <SearchIcon className="w-5 h-5 absolute left-4 top-1/2 -translate-y-1/2 text-gray-400" />
                                <input
                                    type="text"
                                    placeholder={t('searchForBank')}
                                    value={searchTerm}
                                    onChange={(e) => setSearchTerm(e.target.value)}
                                    className="w-full bg-black/20 rounded-full py-2.5 pl-12 pr-4 focus:outline-none focus:ring-2 focus:ring-cyan-500 border border-white/10"
                                />
                            </div>
                            <div className="space-y-2 max-h-64 overflow-y-auto">
                                {filteredBanks.map(bank => (
                                    <button key={bank.name} onClick={() => handleSelectBank(bank)} className="w-full flex items-center space-x-3 p-3 rounded-lg hover:bg-white/10 text-left transition-colors">
                                        <div className="w-10 h-10 rounded-full flex items-center justify-center p-1 bg-white shadow-md">
                                            <img src={bank.logo} alt={bank.name} className="h-full w-full object-contain" />
                                        </div>
                                        <span>{bank.name}</span>
                                    </button>
                                ))}
                            </div>
                        </div>
                    )}
                    {step === 2 && selectedBank && (
                         <div className="text-center">
                            <div className="flex items-center justify-center space-x-4 my-8">
                                <div className="w-16 h-16 rounded-full bg-gradient-to-br from-cyan-400 to-blue-600 shadow-lg flex items-center justify-center font-bold text-xl text-white">
                                    FL
                                </div>
                                
                                <div className="h-1 w-8 bg-gray-600 rounded-full"></div>

                                <div className="w-16 h-16 rounded-full flex items-center justify-center p-2 bg-white shadow-lg">
                                    <img src={selectedBank.logo} alt={`${selectedBank.name} logo`} className="h-full w-full object-contain" />
                                </div>
                            </div>
                            <p className="text-sm text-gray-300 mb-6">
                                {t('linkAccountCredentialPrompt', { bankName: selectedBank.name })}
                            </p>
                            <form onSubmit={handleLink}>
                                <button
                                    type="submit"
                                    disabled={isLinking}
                                    className="w-full bg-gradient-to-r from-cyan-500 to-blue-600 hover:shadow-lg hover:shadow-cyan-500/30 disabled:from-gray-600 disabled:to-gray-700 rounded-lg py-3 font-bold transition-all"
                                >
                                    {isLinking ? t('linking') : t('securelyLinkAccount')}
                                </button>
                                <button type="button" onClick={() => setStep(1)} className="w-full text-center text-cyan-400 hover:underline text-sm py-3 mt-2">
                                    {t('backToBankList')}
                                </button>
                            </form>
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

export default LinkAccountModal;