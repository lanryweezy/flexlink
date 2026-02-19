import React from 'react';
import { ChevronDownIcon, CogIcon } from './icons';
import { useTranslation } from '../lib/i18n';
import ThemeToggle from './ThemeToggle';
import { useTheme } from '../lib/themeContext';

interface HeaderProps {
    isPanelOpen: boolean;
    togglePanel: () => void;
    onOpenSettings: () => void;
}

const Header: React.FC<HeaderProps> = ({ isPanelOpen, togglePanel, onOpenSettings }) => {
    const { t } = useTranslation();
    const { isDarkMode } = useTheme();
    return (
        <header className="flex items-center justify-between p-4">
            <div className="flex items-center space-x-4">
                <div className="relative w-12 h-12">
                    <div className="w-full h-full rounded-full bg-gradient-to-br from-cyan-400 to-blue-600 shadow-lg shadow-cyan-500/30"></div>
                     <div className="w-full h-full rounded-full absolute top-0 left-0 bg-gradient-to-br from-cyan-400 to-blue-600 blur-md opacity-75"></div>
                </div>
                <div>
                    <h1 className="text-xl font-bold text-white tracking-wider">flexlink</h1>
                    <p className="text-xs text-gray-300/80">{t('headerSubtitle')}</p>
                </div>
            </div>
            <div className="flex items-center space-x-1 animate-fade-in">
                <ThemeToggle className="transition-transform hover-scale" />
                <button
                    onClick={onOpenSettings}
                    className="p-2 rounded-full text-gray-300 hover:bg-white/10 hover:text-white focus:outline-none focus:ring-2 focus:ring-cyan-500 transition-smooth hover-scale"
                    aria-label={t('settings')}
                >
                    <CogIcon className="w-6 h-6" />
                </button>
                <button
                    onClick={togglePanel}
                    className="p-2 rounded-full text-gray-300 hover:bg-white/10 hover:text-white focus:outline-none focus:ring-2 focus:ring-cyan-500 transition-smooth hover-scale"
                    aria-label={t('togglePanel')}
                >
                    <ChevronDownIcon className={`w-6 h-6 transition-transform duration-300 ${isPanelOpen ? 'rotate-180' : ''}`} />
                </button>
            </div>
        </header>
    );
};

export default Header;
