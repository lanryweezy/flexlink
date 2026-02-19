import React from 'react';
import { InvestmentPortfolio } from '../types';
import { PieChartIcon } from './icons';
import { useTranslation } from '../lib/i18n';

const InvestmentAdviceCard: React.FC<{ details: InvestmentPortfolio }> = ({ details }) => {
    const { t } = useTranslation();
    
    const PieChart: React.FC<{ data: { percentage: number, color: string }[] }> = ({ data }) => {
        let cumulativePercent = 0;
        const segments = data.map((segment, index) => {
            const startAngle = cumulativePercent * 3.6;
            const endAngle = (cumulativePercent + segment.percentage) * 3.6;
            cumulativePercent += segment.percentage;

            const x1 = 50 + 45 * Math.cos(startAngle * Math.PI / 180);
            const y1 = 50 + 45 * Math.sin(startAngle * Math.PI / 180);
            const x2 = 50 + 45 * Math.cos(endAngle * Math.PI / 180);
            const y2 = 50 + 45 * Math.sin(endAngle * Math.PI / 180);
            const largeArcFlag = segment.percentage > 50 ? 1 : 0;

            return `M 50,50 L ${x1},${y1} A 45,45 0 ${largeArcFlag},1 ${x2},${y2} Z`;
        });

        return (
            <svg viewBox="0 0 100 100" className="w-32 h-32 transform -rotate-90">
                {segments.map((d, index) => (
                    <path key={index} d={d} fill={data[index].color} />
                ))}
            </svg>
        );
    };

    return (
        <div className="p-4 bg-black/20 backdrop-blur-lg rounded-2xl w-full max-w-sm border border-white/10">
            <div className="flex items-center space-x-3 pb-4 border-b border-white/10">
                <PieChartIcon className="w-8 h-8 text-cyan-300" />
                <div>
                    <h3 className="text-lg font-bold text-white">{t('investmentAdviceTitle')}</h3>
                    <p className="text-sm text-gray-400">{t('investmentAdviceFor', { riskProfile: details.riskProfile })}</p>
                </div>
            </div>

            <div className="py-4 flex flex-col md:flex-row items-center gap-4">
                <div className="flex-shrink-0">
                    <PieChart data={details.allocation} />
                </div>
                <div className="text-sm w-full">
                    <ul className="space-y-1.5">
                        {details.allocation.map(item => (
                            <li key={item.asset} className="flex items-center justify-between">
                                <div className="flex items-center">
                                    <span className="w-3 h-3 rounded-full mr-2" style={{ backgroundColor: item.color }}></span>
                                    <span>{item.asset}</span>
                                </div>
                                <span className="font-semibold">{item.percentage}%</span>
                            </li>
                        ))}
                    </ul>
                </div>
            </div>

            <div className="pt-4 border-t border-white/10 space-y-3 text-sm">
                <div>
                    <h4 className="font-semibold text-gray-200 mb-1">{t('marketOutlook')}</h4>
                    <p className="text-gray-300">{details.marketOutlook}</p>
                </div>
                 <div>
                    <h4 className="font-semibold text-gray-200 mb-1">{t('suggestedFunds')}</h4>
                    <ul className="list-disc list-inside text-gray-300">
                        {details.recommendedFunds.map((fund, i) => (
                            <li key={i}>{fund.name} ({fund.type})</li>
                        ))}
                    </ul>
                </div>
            </div>
        </div>
    );
};

export default InvestmentAdviceCard;
