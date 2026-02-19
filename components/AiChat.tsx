import React, { useState, useRef, useEffect, useCallback } from 'react';
import { ChatMessage } from '../types';
import { SendIcon, MicIcon, PaperClipIcon, XMarkIcon, LoadingIcon } from './icons';
import { useTranslation } from '../lib/i18n';

interface AiChatProps {
    messages: ChatMessage[];
    onSendMessage: (text: string, image: string | null) => void;
    isLoading: boolean;
    prefilledCommand?: string;
    onPrefillConsumed?: () => void;
    onOpenCamera: () => void;
    attachedImage: string | null;
    onRemoveAttachment: () => void;
}

const AiChat: React.FC<AiChatProps> = ({ messages, onSendMessage, isLoading, prefilledCommand, onPrefillConsumed, onOpenCamera, attachedImage, onRemoveAttachment }) => {
    const { t, language } = useTranslation();
    const [inputText, setInputText] = useState('');
    const [isListening, setIsListening] = useState(false);
    const scrollRef = useRef<HTMLDivElement>(null);
    const speechRecognitionRef = useRef<any>(null);

    useEffect(() => {
        if (scrollRef.current) {
            scrollRef.current.scrollTop = scrollRef.current.scrollHeight;
        }
    }, [messages]);

    useEffect(() => {
        if (prefilledCommand) {
            setInputText(prefilledCommand);
            onPrefillConsumed?.();
        }
    }, [prefilledCommand, onPrefillConsumed]);

    const handleSpeech = useCallback(() => {
        if (isListening) {
            speechRecognitionRef.current?.stop();
            setIsListening(false);
            return;
        }

        const SpeechRecognition = (window as any).SpeechRecognition || (window as any).webkitSpeechRecognition;
        if (!SpeechRecognition) {
            alert("Speech recognition not supported in this browser.");
            return;
        }

        const recognition = new SpeechRecognition();
        recognition.continuous = false;
        recognition.lang = language;
        recognition.interimResults = false;

        recognition.onresult = (event: any) => {
            const transcript = event.results[0][0].transcript;
            setInputText(transcript);
            onSendMessage(transcript, attachedImage);
            setIsListening(false);
        };
        
        recognition.onerror = (event: any) => {
            console.error("Speech recognition error", event.error);
            setIsListening(false);
        };

        recognition.onend = () => {
            setIsListening(false);
        };

        recognition.start();
        setIsListening(true);
        speechRecognitionRef.current = recognition;
    }, [isListening, onSendMessage, attachedImage, language]);

    const handleSubmit = (e: React.FormEvent) => {
        e.preventDefault();
        if (inputText.trim() || attachedImage) {
            onSendMessage(inputText, attachedImage);
            setInputText('');
        }
    };

    return (
        <div className="flex flex-col h-full">
            <div ref={scrollRef} className="flex-grow p-4 space-y-4 overflow-y-auto no-scrollbar">
                {messages.map((msg) => (
                    <div key={msg.id}>
                        <div className={`flex flex-col ${msg.sender === 'user' ? 'items-end' : 'items-start'}`}>
                            <div className={`max-w-xs md:max-w-md lg:max-w-lg p-3 rounded-2xl shadow-lg ${msg.sender === 'user' ? 'bg-gradient-to-br from-cyan-500 to-blue-600 text-white' : 'bg-white/10 backdrop-blur-md border border-white/10 text-gray-200'}`}>
                                {msg.image && <img src={msg.image} alt="User attachment" className="rounded-lg mb-2 max-h-48" />}
                                {msg.component ? msg.component : msg.text ? <p className="whitespace-pre-wrap text-sm">{msg.text}</p> : null}
                            </div>
                        </div>
                        {msg.actions && msg.sender === 'ai' && (
                            <div className="flex justify-start mt-2 space-x-2">
                                {msg.actions.map((action, index) => (
                                    <button
                                        key={index}
                                        onClick={action.onClick}
                                        disabled={!msg.actionsEnabled}
                                        className="px-4 py-2 text-sm font-semibold text-white bg-gradient-to-r from-cyan-500 to-blue-600 rounded-full hover:shadow-lg hover:shadow-cyan-500/20 disabled:from-gray-600 disabled:to-gray-700 disabled:cursor-not-allowed disabled:text-gray-400 transition-all"
                                    >
                                        {action.text}
                                    </button>
                                ))}
                            </div>
                        )}
                    </div>
                ))}
                 {isLoading && (
                    <div className="flex justify-start">
                        <div className="max-w-xs md:max-w-md lg:max-w-lg px-4 py-3 rounded-2xl bg-white/10 backdrop-blur-md border border-white/10 flex items-center space-x-2">
                             <LoadingIcon className="w-6 h-6" />
                        </div>
                    </div>
                )}
            </div>

            <div className="flex-shrink-0 p-2 bg-black/20 border-t border-white/10">
                {attachedImage && (
                    <div className="p-2 relative w-24">
                        <img src={attachedImage} alt="Attachment preview" className="h-20 w-20 rounded-lg object-cover" />
                        <button 
                            onClick={onRemoveAttachment} 
                            className="absolute -top-1 -right-1 bg-gray-900/70 text-white rounded-full p-1 backdrop-blur-sm"
                        >
                            <XMarkIcon className="w-4 h-4" />
                        </button>
                    </div>
                )}
                <form onSubmit={handleSubmit} className="flex items-center space-x-2">
                     <button
                        type="button"
                        onClick={onOpenCamera}
                        className="p-3 text-gray-400 hover:bg-white/10 hover:text-white rounded-full transition-colors"
                        aria-label={t('attachFile')}
                    >
                        <PaperClipIcon className="w-5 h-5" />
                    </button>
                    <button
                        type="button"
                        onClick={handleSpeech}
                        className={`p-3 rounded-full transition-colors ${isListening ? 'bg-red-500 text-white animate-pulse' : 'text-gray-400 hover:bg-white/10 hover:text-white'}`}
                        aria-label={t('useMicrophone')}
                    >
                        <MicIcon className="w-5 h-5" />
                    </button>
                    <input
                        type="text"
                        value={inputText}
                        onChange={(e) => setInputText(e.target.value)}
                        placeholder={attachedImage ? t('chatPlaceholderWithImage') : t('chatPlaceholder')}
                        className="flex-grow bg-black/20 border border-white/10 rounded-full py-2.5 px-4 focus:outline-none focus:ring-2 focus:ring-cyan-500 text-white placeholder-gray-500"
                        disabled={isLoading}
                    />
                    <button
                        type="submit"
                        className="p-3 bg-gradient-to-br from-cyan-500 to-blue-600 text-white rounded-full hover:shadow-lg hover:shadow-cyan-500/30 disabled:from-gray-600 disabled:to-gray-700 disabled:cursor-not-allowed transition-all"
                        disabled={isLoading || (!inputText.trim() && !attachedImage)}
                        aria-label={t('sendMessage')}
                    >
                        <SendIcon className="w-5 h-5" />
                    </button>
                </form>
            </div>
             <style dangerouslySetInnerHTML={{__html: `.no-scrollbar::-webkit-scrollbar { display: none; } .no-scrollbar { -ms-overflow-style: none; scrollbar-width: none; }`}} />
        </div>
    );
};

export default AiChat;