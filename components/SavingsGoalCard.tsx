
import React from 'react';
import { SavingsGoal } from '../types';

interface SavingsGoalCardProps {
    goal: SavingsGoal;
}

const SavingsGoalCard: React.FC<SavingsGoalCardProps> = ({ goal }) => {
    const progress = Math.min((goal.currentAmount / goal.targetAmount) * 100, 100);
    const formatter = new Intl.NumberFormat('en-NG', { style: 'currency', currency: 'NGN', notation: 'compact', minimumFractionDigits: 2 });

    return (
        <div className="bg-white/5 backdrop-blur-md rounded-2xl p-4 border border-white/10">
            <div className="flex items-center justify-between">
                <div className="flex items-center space-x-3">
                    <span className="text-3xl">{goal.emoji}</span>
                    <div>
                        <p className="font-semibold text-white">{goal.name}</p>
                        <p className="text-xs text-gray-300/70">
                            {formatter.format(goal.currentAmount)} of {formatter.format(goal.targetAmount)}
                        </p>
                    </div>
                </div>
                <span className="text-sm font-semibold text-cyan-300">{Math.floor(progress)}%</span>
            </div>
            <div className="mt-3 h-2 w-full bg-black/20 rounded-full overflow-hidden">
                <div
                    className="h-full bg-gradient-to-r from-cyan-400 to-blue-500 rounded-full transition-all duration-500 ease-out"
                    style={{ width: `${progress}%` }}
                />
            </div>
        </div>
    );
};

export default SavingsGoalCard;
