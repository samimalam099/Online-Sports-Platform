import React from 'react';

interface MetricCardProps {
  title: string;
  value: string | number;
  subtitle?: string;
  icon: React.ReactNode;
  onClick?: () => void;
  trend?: {
    value: string;
    isPositive: boolean;
  };
}

export const MetricCard: React.FC<MetricCardProps> = ({
  title,
  value,
  subtitle,
  icon,
  onClick,
  trend,
}) => {
  return (
    <div
      onClick={onClick}
      role={onClick ? 'button' : undefined}
      tabIndex={onClick ? 0 : undefined}
      onKeyDown={
        onClick
          ? (e) => {
              if (e.key === 'Enter' || e.key === ' ') {
                e.preventDefault();
                onClick();
              }
            }
          : undefined
      }
      className={`bg-surface border border-line rounded-xl p-4 shadow-xs transition-all duration-150 ${
        onClick
          ? 'hover:border-brand/50 hover:bg-surface-subtle/40 cursor-pointer active:scale-[0.99] focus:outline-none focus:ring-2 focus:ring-brand/40 group'
          : ''
      }`}
    >
      <div className="flex items-center justify-between">
        <span className="text-[11px] font-medium text-ink-muted group-hover:text-brand transition-colors uppercase tracking-wider">
          {title}
        </span>
        <div className="p-2 bg-brand-soft text-brand rounded-lg">{icon}</div>
      </div>
      <div className="mt-2.5">
        <div className="text-xl font-semibold text-ink-primary tabular-nums">{value}</div>
        {(subtitle || trend) && (
          <div className="flex items-center gap-2 mt-1">
            {trend && (
              <span className={`text-xs font-medium ${trend.isPositive ? 'text-emerald-600 dark:text-emerald-400' : 'text-rose-600 dark:text-rose-400'}`}>
                {trend.isPositive ? '↑' : '↓'} {trend.value}
              </span>
            )}
            {subtitle && <span className="text-[11px] text-ink-muted">{subtitle}</span>}
          </div>
        )}
      </div>
    </div>
  );
};
