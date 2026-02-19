import React from 'react';
import { UserCircleIcon, ShieldCheckIcon, BrainIcon, ChevronRightIcon, BookOpenIcon, LanguageIcon } from './icons';
import { SettingsView } from '../types';
import { useTranslation } from '../lib/i18n';

interface SettingsMenuListProps {
    onNavigate: (view: SettingsView) => void;
}

const SettingsMenuList: React.FC<SettingsMenuListProps> = ({ onNavigate }) => {
    const { t } = useTranslation();
    const menuItems = [
        {
            icon: UserCircleIcon,
            title: t('menuProfileTitle'),
            description: t('menuProfileDesc'),
            view: 'profile' as SettingsView,
            disabled: true,
        },
        {
            icon: ShieldCheckIcon,
            title: t('menuSecurityTitle'),
            description: t('menuSecurityDesc'),
            view: 'security' as SettingsView,
            disabled: true,
        },
        {
            icon: BrainIcon,
            title: t('menuKnowledgeBaseTitle'),
            description: t('menuKnowledgeBaseDesc'),
            view: 'knowledge_base' as SettingsView,
            disabled: false,
        },
        {
            icon: BookOpenIcon,
            title: t('menuCommandGuideTitle'),
            description: t('menuCommandGuideDesc'),
            view: 'command_guide' as SettingsView,
            disabled: false,
        },
         {
            icon: LanguageIcon,
            title: t('menuLanguageTitle'),
            description: t('menuLanguageDesc'),
            view: 'language' as SettingsView,
            disabled: false,
        },
    ];

    return (
        <div className="p-4">
            <ul className="space-y-2">
                {menuItems.map(item => (
                    <li key={item.view}>
                        <button
                            onClick={() => onNavigate(item.view)}
                            disabled={item.disabled}
                            className="w-full flex items-center justify-between p-4 rounded-xl text-left transition-colors bg-white/5 hover:bg-white/10 disabled:opacity-50 disabled:cursor-not-allowed disabled:hover:bg-white/5"
                        >
                            <div className="flex items-center space-x-4">
                                <item.icon className="w-7 h-7 text-cyan-300" />
                                <div>
                                    <p className="font-semibold text-white">{item.title}</p>
                                    <p className="text-sm text-gray-300/80">{item.description}</p>
                                </div>
                            </div>
                            {!item.disabled && <ChevronRightIcon className="w-5 h-5 text-gray-500" />}
                        </button>
                    </li>
                ))}
            </ul>
        </div>
    );
};

export default SettingsMenuList;
