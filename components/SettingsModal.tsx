import React, { useState } from 'react';
import { XMarkIcon, ArrowLeftIcon } from './icons';
import SettingsMenuList from './SettingsMenuList';
import KnowledgeBaseSettings from './KnowledgeBaseSettings';
import KnowledgeSpace from './KnowledgeSpace';
import LanguageSettings from './LanguageSettings';
import { KnowledgeBase, SettingsView, Language } from '../types';

interface SettingsModalProps {
    onClose: () => void;
    onUseCommand: (command: string) => void;
    knowledgeBase: KnowledgeBase;
    onDeleteKnowledgeItem: (itemId: string) => void;
    currentLanguage: Language;
    onSetLanguage: (language: Language) => void;
}

const SettingsModal: React.FC<SettingsModalProps> = ({ onClose, onUseCommand, knowledgeBase, onDeleteKnowledgeItem, currentLanguage, onSetLanguage }) => {
    const [view, setView] = useState<SettingsView>('menu');

    const getViewTitle = (currentView: SettingsView): string => {
        switch (currentView) {
            case 'knowledge_base':
                return 'Knowledge Base';
            case 'command_guide':
                return 'Command Guide';
            case 'profile':
                return 'Profile';
            case 'security':
                return 'Security';
            case 'language':
                return 'Language';
            case 'menu':
            default:
                return 'Settings';
        }
    };
    
    const renderContent = () => {
        switch (view) {
            case 'knowledge_base':
                return <KnowledgeBaseSettings 
                            knowledgeBase={knowledgeBase} 
                            onDelete={onDeleteKnowledgeItem} 
                        />;
            case 'command_guide':
                return <KnowledgeSpace
                            onUseCommand={onUseCommand}
                        />;
            case 'language':
                return <LanguageSettings
                            currentLanguage={currentLanguage}
                            onSetLanguage={onSetLanguage}
                        />;
            case 'menu':
            default:
                return <SettingsMenuList onNavigate={setView} />;
        }
    };

    return (
        <div className="fixed inset-0 bg-black bg-opacity-80 backdrop-blur-lg flex flex-col justify-end z-50 animate-fade-in">
            <div className="bg-gray-900/50 backdrop-blur-2xl border-t border-white/10 rounded-t-2xl w-full max-h-[90vh] flex flex-col animate-slide-up">
                <header className="flex items-center justify-between p-4 border-b border-white/10 flex-shrink-0">
                    <div className="flex items-center space-x-2 w-1/4">
                       {view !== 'menu' && (
                            <button onClick={() => setView('menu')} className="p-1 rounded-full text-gray-300 hover:bg-white/10 hover:text-white transition-colors">
                                <ArrowLeftIcon className="w-6 h-6" />
                            </button>
                        )}
                    </div>
                    <div className="w-1/2 text-center">
                        <h2 className="text-lg font-bold">{getViewTitle(view)}</h2>
                    </div>
                    <div className="w-1/4 flex justify-end">
                        <button onClick={onClose} className="p-1 rounded-full text-gray-300 hover:bg-white/10 hover:text-white transition-colors">
                            <XMarkIcon className="w-6 h-6" />
                        </button>
                    </div>
                </header>

                <div className="overflow-y-auto no-scrollbar">
                    {renderContent()}
                </div>
            </div>
            <style dangerouslySetInnerHTML={{__html: `
                @keyframes slide-up {
                    from { transform: translateY(100%); }
                    to { transform: translateY(0); }
                }
                @keyframes fade-in {
                    from { opacity: 0; }
                    to { opacity: 1; }
                }
                .animate-slide-up { animation: slide-up 0.3s ease-out; }
                .animate-fade-in { animation: fade-in 0.3s ease-out; }
                .no-scrollbar::-webkit-scrollbar { display: none; }
                .no-scrollbar { -ms-overflow-style: none; scrollbar-width: none; }
            `}} />
        </div>
    );
};

export default SettingsModal;