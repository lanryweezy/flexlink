import React from 'react';
import { CreditReport } from '../types';
import { GaugeIcon, CheckIcon } from './icons';
import { useTranslation } from '../lib/i18n';

const CreditReportCard: React.FC<{ details: CreditReport }> = ({ details }) => {
    const { t } = useTranslation();
    const scorePercentage = ((details.score - 300) / (850 - 300)) * 100;

    const getTierColor = (tier: CreditReport['tier']) => {
        switch (tier) {
            case 'Excellent': return 'text-green-400';
            case 'Good': return 'text-cyan-400';
            case 'Fair': return 'text-yellow-400';
            case 'Poor': return 'text-red-400';
            default: return 'text-gray-400';
        }
    };

    return (
        <div className="p-4 bg-black/20 backdrop-blur-lg rounded-2xl w-full max-w-sm border border-white/10">
            <div className="flex items-center space-x-3 pb-4 border-b border-white/10">
                <GaugeIcon className="w-8 h-8 text-cyan-300" />
                <div>
                    <h3 className="text-lg font-bold text-white">{t('creditScoreTitle')}</h3>
                    <p className="text-sm text-gray-400">{t('creditScoreDate', { date: new Date(details.generatedAt).toLocaleDateString() })}</p>
                </div>
            </div>

            <div className="py-6 text-center">
                <div className="relative w-40 h-20 mx-auto overflow-hidden">
                    <div className="absolute top-0 left-0 w-full h-full border-8 border-gray-700 rounded-t-full border-b-0"></div>
                    <div 
                        className="absolute top-0 left-0 w-full h-full border-8 border-b-0 rounded-t-full transition-all duration-1000 ease-out"
                        style={{ 
                            transform: `rotate(${(scorePercentage / 100) * 1.8 - 90}deg)`,
                            borderColor: getTierColor(details.tier).replace('text-', '').replace('-400', ''),
                            clipPath: 'polygon(0% 0%, 100% 0%, 100% 50%, 0% 50%)',
                        }}
                    ></div>
                     <div className="absolute bottom-0 w-full text-center">
                        <span className={`text-5xl font-bold ${getTierColor(details.tier)}`}>{details.score}</span>
                        <p className={`text-md font-semibold ${getTierColor(details.tier)}`}>{details.tier}</p>
                    </div>
                </div>
            </div>

            <div className="space-y-4">
                <div>
                    <h4 className="font-semibold text-gray-200 mb-2">{t('keyFactors')}</h4>
                    <ul className="space-y-1 text-sm">
                        {details.factors.positive.map((factor, i) => (
                             <li key={i} className="flex items-start">
                                <CheckIcon className="w-4 h-4 text-green-400 mr-2 mt-0.5 flex-shrink-0" />
                                <span>{factor}</span>
                             </li>
                        ))}
                        {details.factors.negative.map((factor, i) => (
                             <li key={i} className="flex items-start">
                                <span className="w-4 h-4 text-red-400 mr-2 mt-0.5 flex-shrink-0 font-bold">!</span>
                                <span>{factor}</span>
                             </li>
                        ))}
                    </ul>
                </div>
                 <div>
                    <h4 className="font-semibold text-gray-200 mb-2">{t('recommendations')}</h4>
                    <ul className="space-y-1 text-sm list-disc list-inside text-gray-300">
                       {details.recommendations.map((rec, i) => <li key={i}>{rec}</li>)}
                    </ul>
                </div>
            </div>
        </div>
    );
};

export default CreditReportCard;
