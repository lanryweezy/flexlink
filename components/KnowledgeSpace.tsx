import React from 'react';
import { AUTOMATION_COMMANDS } from '../constants';
import { useTranslation } from '../lib/i18n';

interface KnowledgeSpaceProps {
    onUseCommand: (command: string) => void;
}

const KnowledgeSpace: React.FC<KnowledgeSpaceProps> = ({ onUseCommand }) => {
    const { t } = useTranslation();
    return (
        <div className="p-4">
            <p className="text-sm text-center text-gray-300/80 mb-6">
                {t('commandGuidePrompt')}
            </p>

            <div className="space-y-4">
                {AUTOMATION_COMMANDS.map((cmd) => {
                    const translatedCmd = t(`automationCommands.${cmd.title}`) as { title: string, description: string };
                    return (
                        <div key={cmd.title} className="bg-white/5 backdrop-blur-md border border-white/10 p-4 rounded-xl">
                            <h4 className="font-semibold text-white">{translatedCmd.title}</h4>
                            <p className="text-sm text-gray-300 mt-1 mb-4">{translatedCmd.description}</p>
                            <button 
                                onClick={() => onUseCommand(cmd.command)}
                                className="w-full py-2 bg-gradient-to-r from-cyan-500 to-blue-600 text-white rounded-lg text-sm font-semibold hover:shadow-lg hover:shadow-cyan-500/20 transition-all"
                            >
                                {t('useCommand')}
                            </button>
                        </div>
                    )
                })}
            </div>
        </div>
    );
};

export default KnowledgeSpace;