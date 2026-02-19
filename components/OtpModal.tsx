import React, { useState, useRef, useEffect } from 'react';
import { XMarkIcon } from './icons';
import { useTranslation } from '../lib/i18n';

interface OtpModalProps {
    onClose: () => void;
    onVerify: (otp: string) => void;
}

const OtpModal: React.FC<OtpModalProps> = ({ onClose, onVerify }) => {
    const { t } = useTranslation();
    const [otp, setOtp] = useState<string[]>(new Array(6).fill(''));
    const inputRefs = useRef<(HTMLInputElement | null)[]>([]);

    useEffect(() => {
        inputRefs.current[0]?.focus();
    }, []);

    const handleChange = (e: React.ChangeEvent<HTMLInputElement>, index: number) => {
        const value = e.target.value;
        if (isNaN(Number(value))) return;

        const newOtp = [...otp];
        newOtp[index] = value;
        setOtp(newOtp);

        if (value && index < 5) {
            inputRefs.current[index + 1]?.focus();
        }
    };

    const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>, index: number) => {
        if (e.key === 'Backspace' && !otp[index] && index > 0) {
            inputRefs.current[index - 1]?.focus();
        }
    };
    
    const handleSubmit = () => {
        const otpString = otp.join('');
        if (otpString.length === 6) {
            onVerify(otpString);
        }
    };

    return (
        <div className="fixed inset-0 bg-black bg-opacity-80 backdrop-blur-lg flex justify-center items-end sm:items-center z-50 animate-fade-in">
            <div className="bg-gray-900/50 backdrop-blur-2xl border border-white/10 rounded-t-2xl sm:rounded-2xl w-full max-w-sm animate-slide-up">
                <header className="flex items-center justify-between p-4 border-b border-white/10">
                    <h2 className="text-lg font-bold">{t('enterOTP')}</h2>
                     <button onClick={onClose} className="p-1 rounded-full text-gray-400 hover:bg-white/10 hover:text-white transition-colors">
                        <XMarkIcon className="w-6 h-6" />
                    </button>
                </header>

                <div className="p-6 text-center">
                    <p className="text-gray-300">
                        {t('otpPrompt')}
                    </p>
                    <div className="flex justify-center gap-2 my-6">
                        {otp.map((digit, index) => (
                            <input
                                key={index}
                                ref={el => { inputRefs.current[index] = el; }}
                                type="text"
                                maxLength={1}
                                value={digit}
                                onChange={(e) => handleChange(e, index)}
                                onKeyDown={(e) => handleKeyDown(e, index)}
                                className="w-12 h-14 bg-black/20 border border-white/10 rounded-lg text-center text-2xl font-bold focus:outline-none focus:ring-2 focus:ring-cyan-500 focus:bg-black/40 transition-all"
                            />
                        ))}
                    </div>
                    <button
                        onClick={handleSubmit}
                        className="w-full bg-gradient-to-r from-cyan-500 to-blue-600 hover:shadow-lg hover:shadow-cyan-500/30 rounded-lg py-3 font-bold transition-all"
                    >
                        {t('verifyTransaction')}
                    </button>
                     <button className="mt-4 text-sm text-cyan-400 hover:underline">{t('resendOTP')}</button>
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

export default OtpModal;