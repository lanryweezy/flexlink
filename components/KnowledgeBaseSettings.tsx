import React from 'react';
import { KnowledgeBase } from '../types';
import { TrashIcon, BrainIcon } from './icons';
import { useTranslation } from '../lib/i18n';

interface KnowledgeBaseSettingsProps {
    knowledgeBase: KnowledgeBase;
    onDelete: (itemId: string) => void;
}

const KnowledgeBaseSettings: React.FC<KnowledgeBaseSettingsProps> = ({ knowledgeBase, onDelete }) => {
    const { t } = useTranslation();
    return (
        <div className="p-4">
            <p className="text-sm text-center text-gray-300/80 mb-6">
                {t('knowledgeBasePrompt')}
            </p>

            {knowledgeBase.length > 0 ? (
                <ul className="space-y-3">
                    {knowledgeBase.map(item => (
                        <li key={item.id} className="bg-white/5 backdrop-blur-md border border-white/10 p-3 rounded-xl flex items-center justify-between">
                            <div>
                                <p className="font-semibold text-white capitalize">{item.name}</p>
                                {item.type === 'recipient_alias' && (
                                    <p className="text-sm text-gray-300 font-mono">
                                        {item.value.accountNumber} ({item.value.bankName})
                                    </p>
                                )}
                            </div>
                            <button
                                onClick={() => onDelete(item.id)}
                                className="p-2 rounded-full text-gray-400 hover:bg-red-500/20 hover:text-red-400 transition-colors"
                                title={t('deleteItemTitle', { name: item.name })}
                            >
                                <TrashIcon className="w-5 h-5" />
                            </button>
                        </li>
                    ))}
                </ul>
            ) : (
                <div className="text-center py-10 px-4 bg-black/10 rounded-xl border border-white/10">
                    <BrainIcon className="w-12 h-12 text-cyan-400/50 mx-auto" />
                    <p className="text-gray-300 mt-4">{t('knowledgeBaseEmpty')}</p>
                    <p className="text-sm text-gray-500 mt-1">{t('knowledgeBaseEmptySub')}</p>
                </div>
            )}
        </div>
    );
};

export default KnowledgeBaseSettings;
