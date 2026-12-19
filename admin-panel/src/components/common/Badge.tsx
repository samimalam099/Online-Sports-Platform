import React from 'react';

export type BadgeVariant = 'success' | 'warning' | 'danger' | 'info' | 'neutral';

interface BadgeProps {
  variant?: BadgeVariant;
  children: React.ReactNode;
  className?: string;
}

export const Badge: React.FC<BadgeProps> = ({ variant = 'neutral', children, className = '' }) => {
  const styles: Record<BadgeVariant, string> = {
    success: 'bg-emerald-500/10 text-emerald-700 border-emerald-500/20 dark:bg-[#34D399]/10 dark:text-[#34D399] dark:border-[#34D399]/25',
    warning: 'bg-amber-500/10 text-amber-700 border-amber-500/20 dark:bg-[#FBBF24]/10 dark:text-[#FBBF24] dark:border-[#FBBF24]/25',
    danger: 'bg-rose-500/10 text-rose-700 border-rose-500/20 dark:bg-[#F87171]/10 dark:text-[#F87171] dark:border-[#F87171]/25',
    info: 'bg-indigo-500/10 text-indigo-700 border-indigo-500/20 dark:bg-[#4C92F5]/15 dark:text-[#6BA7FC] dark:border-[#4C92F5]/30',
    neutral: 'bg-surface-subtle text-ink-secondary border-line',
  };

  return (
    <span className={`inline-flex items-center px-2 py-0.5 rounded-md text-[11px] font-medium border whitespace-nowrap ${styles[variant]} ${className}`}>
      {children}
    </span>
  );
};
