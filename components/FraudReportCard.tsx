import React from 'react';
import { FraudReport } from '../types';
import { AlertTriangleIcon } from './icons';
import { useTranslation } from '../lib/i18n';

const FraudReportCard: React.FC<{ details: FraudReport }> = ({ details }) => {
    const { t } = useTranslation();
    const formatter = new Intl.NumberFormat('en-NG', { style: 'currency', currency: 'NGN' });

    const getRiskColor = (level: FraudReport['riskLevel']) => {
        switch (level) {
            case 'Critical':
            case 'High':
                return 'border-red-500/50 text-red-400';
            case 'Medium':
                return 'border-yellow-500/50 text-yellow-400';
            case 'Low':
            default:
                return 'border-green-500/50 text-green-400';
        }
    };

    return (
        <div className={`p-4 bg-black/20 backdrop-blur-lg rounded-2xl w-full max-w-sm border border-white/10`}>
            <div className="flex items-center space-x-3 pb-4 border-b border-white/10">
                <AlertTriangleIcon className="w-8 h-8 text-cyan-300" />
                <div>
                    <h3 className="text-lg font-bold text-white">{t('fraudReportTitle')}</h3>
                    <p className="text-sm text-gray-400">{t('fraudReportAnalysisOf', { id: details.transaction.id.slice(-6) })}</p>
                </div>
            </div>

            <div className={`my-4 p-3 rounded-lg border-2 text-center ${getRiskColor(details.riskLevel)}`}>
                <p className="font-bold text-lg">{t('fraudRiskDetected', { level: details.riskLevel })}</p>
                <p className="text-sm">{t('fraudProbability', { probability: (details.fraudProbability * 100).toFixed(1) })}</p>
            </div>
            
            <div className="space-y-3 text-sm">
                <h4 className="font-semibold text-gray-200">{t('transactionDetails')}</h4>
                 <div className="flex justify-between">
                    <span className="text-gray-400">{t('amount')}</span>
                    <span className="font-medium text-gray-200">{formatter.format(details.transaction.amount)}</span>
                </div>
                 <div className="flex justify-between">
                    <span className="text-gray-400">{t('description')}</span>
                    <span className="font-medium text-gray-200">{details.transaction.description}</span>
                </div>
                <div className="flex justify-between">
                    <span className="text-gray-400">{t('date')}</span>
                    <span className="font-medium text-gray-200">{new Date(details.transaction.date).toLocaleString()}</span>
                </div>

                <div className="pt-3 border-t border-white/10">
                     <h4 className="font-semibold text-gray-200 mb-1">{t('analysisFactors')}</h4>
                     <ul className="list-disc list-inside text-gray-300">
                        {details.reasons.map((reason, i) => (
                            <li key={i}>{reason}</li>
                        ))}
                     </ul>
                </div>
            </div>
        </div>
    );
};

export default FraudReportCard;
