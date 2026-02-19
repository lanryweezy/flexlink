import React from 'react';
import { Account, SavingsGoal } from '../types';
import SavingsGoalCard from './SavingsGoalCard';
import { useTranslation } from '../lib/i18n';

interface SavingsGoalsListProps {
    accounts: Account[];
}

const SavingsGoalsList: React.FC<SavingsGoalsListProps> = ({ accounts }) => {
    const { t } = useTranslation();
    const allGoals = accounts.flatMap(acc => acc.savingsGoals || [])
        .filter(goal => goal.status === 'active');

    if (allGoals.length === 0) {
        return null; // Don't render the section if there are no active goals
    }

    return (
        <div className="mt-6">
            <h3 className="text-sm text-gray-300/80 uppercase tracking-widest mb-3">{t('yourGoals')}</h3>
            <div className="space-y-3">
                {allGoals.map(goal => (
                    <SavingsGoalCard key={goal.id} goal={goal} />
                ))}
            </div>
        </div>
    );
};

export default SavingsGoalsList;
