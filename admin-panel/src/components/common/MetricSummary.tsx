import React from 'react';

export interface MetricSummaryItem {
  id?: string;
  label: string;
  value: string | number | null | undefined;
  hint?: string;
  tone?: 'default' | 'brand' | 'accent' | 'warning' | 'danger';
  isCurrency?: boolean;
  onClick?: () => void;
}

interface MetricSummaryProps {
  items: MetricSummaryItem[];
  loading?: boolean;
  columns?: 2 | 3 | 4 | 5 | 6;
}

export const MetricSummary: React.FC<MetricSummaryProps> = ({
  items,
  loading = false,
  columns = 4,
}) => {
  const gridCols: Record<number, string> = {
    2: 'grid-cols-1 sm:grid-cols-2',
    3: 'grid-cols-1 sm:grid-cols-3',
    4: 'grid-cols-2 lg:grid-cols-4',
    5: 'grid-cols-2 lg:grid-cols-5',
    6: 'grid-cols-2 sm:grid-cols-3 lg:grid-cols-6',
  };

  const toneText: Record<NonNullable<MetricSummaryItem['tone']>, string> = {
    default: 'text-ink-primary',
    brand: 'text-brand',
    accent: 'text-accent',
    warning: 'text-amber-600 dark:text-amber-400',
    danger: 'text-rose-600 dark:text-rose-400',
  };

  if (loading) {
    return (
      <div className={`grid ${gridCols[columns]} gap-3`}>
        {Array.from({ length: items.length || columns }).map((_, idx) => (
          <div key={idx} className="bg-surface border border-line rounded-xl px-4 py-3 space-y-2">
            <div className="h-3 w-20 bg-surface-subtle animate-pulse rounded" />
            <div className="h-6 w-16 bg-surface-subtle animate-pulse rounded" />
          </div>
        ))}
      </div>
    );
  }

  return (
    <div className={`grid ${gridCols[columns]} gap-3`}>
      {items.map((item, idx) => {
        const isUnavailable = item.value === null || item.value === undefined || item.value === '';
        const clickable = Boolean(item.onClick);
        return (
          <div
            key={item.id || item.label || idx}
            role={clickable ? 'button' : undefined}
            tabIndex={clickable ? 0 : undefined}
            onClick={item.onClick}
            onKeyDown={
              clickable
                ? (e) => {
                    if (e.key === 'Enter' || e.key === ' ') {
                      e.preventDefault();
                      item.onClick?.();
                    }
                  }
                : undefined
            }
            className={`bg-surface border border-line rounded-xl px-4 py-3 transition-colors ${
              clickable
                ? 'cursor-pointer hover:border-brand/50 hover:bg-surface-subtle/50 focus:outline-none focus:ring-2 focus:ring-brand/40'
                : ''
            }`}
          >
            <div className="text-[11px] font-medium text-ink-muted truncate">{item.label}</div>
            <div
              className={`mt-1 text-lg font-semibold tabular-nums tracking-tight ${
                isUnavailable ? 'text-ink-muted text-sm font-normal' : toneText[item.tone || 'default']
              }`}
            >
              {isUnavailable ? 'Unavailable' : item.value}
            </div>
            {item.hint && (
              <div className="text-[11px] text-ink-muted mt-0.5 truncate">{item.hint}</div>
            )}
          </div>
        );
      })}
    </div>
  );
};
