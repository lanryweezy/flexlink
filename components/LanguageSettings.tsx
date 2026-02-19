import React from 'react';
import { Language } from '../types';
import { CheckIcon } from './icons';

interface LanguageSettingsProps {
  currentLanguage: Language;
  onSetLanguage: (language: Language) => void;
}

const LanguageSettings: React.FC<LanguageSettingsProps> = ({ currentLanguage, onSetLanguage }) => {
  const languages: { code: Language; name: string; nativeName: string }[] = [
    { code: 'en', name: 'English', nativeName: 'English' },
    { code: 'yo', name: 'Yoruba', nativeName: 'Yorùbá' },
    { code: 'ig', name: 'Igbo', nativeName: 'Asụsụ Igbo' },
    { code: 'ha', name: 'Hausa', nativeName: 'Harshen Hausa' },
  ];

  return (
    <div className="p-4">
      <p className="text-sm text-center text-gray-300/80 mb-6">
        Choose your preferred language for the app and the AI assistant.
      </p>

      <ul className="space-y-2">
        {languages.map(lang => (
          <li key={lang.code}>
            <button
              onClick={() => onSetLanguage(lang.code)}
              className="w-full flex items-center justify-between p-4 rounded-xl text-left transition-colors bg-white/5 hover:bg-white/10"
            >
              <div>
                <p className="font-semibold text-white">{lang.name}</p>
                <p className="text-sm text-gray-300/80">{lang.nativeName}</p>
              </div>
              {currentLanguage === lang.code && (
                <CheckIcon className="w-6 h-6 text-cyan-400" />
              )}
            </button>
          </li>
        ))}
      </ul>
    </div>
  );
};

export default LanguageSettings;
