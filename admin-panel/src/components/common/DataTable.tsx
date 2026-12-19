import React from 'react';
import { EmptyState } from './EmptyState';

export interface DataTableColumn<T> {
  key: string;
  header: string;
  align?: 'left' | 'center' | 'right';
  width?: string;
  render: (row: T) => React.ReactNode;
}

interface DataTableProps<T> {
  columns: DataTableColumn<T>[];
  data: T[];
  keyExtractor: (row: T, index: number) => string;
  loading?: boolean;
  isRefreshing?: boolean;
  skeletonRows?: number;
  emptyTitle?: string;
  emptyDescription?: string;
  emptyAction?: React.ReactNode;
  onRowClick?: (row: T) => void;
  footer?: React.ReactNode;
}

export function DataTable<T>({
  columns,
  data,
  keyExtractor,
  loading = false,
  isRefreshing = false,
  skeletonRows = 6,
  emptyTitle = 'No records found',
  emptyDescription = 'Try adjusting your search or filter criteria.',
  emptyAction,
  onRowClick,
  footer,
}: DataTableProps<T>) {
  const alignClass = (align?: 'left' | 'center' | 'right') => {
    if (align === 'right') return 'text-right';
    if (align === 'center') return 'text-center';
    return 'text-left';
  };

  if (loading && data.length === 0) {
    return (
      <div className="bg-surface border border-line rounded-xl overflow-hidden">
        <div className="divide-y divide-line">
          {Array.from({ length: skeletonRows }).map((_, r) => (
            <div key={r} className="flex items-center gap-4 px-4 py-3">
              <div className="h-4 w-1/4 bg-surface-subtle animate-pulse rounded" />
              <div className="h-4 w-1/3 bg-surface-subtle animate-pulse rounded" />
              <div className="h-4 w-1/5 bg-surface-subtle animate-pulse rounded ml-auto" />
            </div>
          ))}
        </div>
      </div>
    );
  }

  if (!loading && data.length === 0) {
    return (
      <EmptyState
        title={emptyTitle}
        description={emptyDescription}
        action={emptyAction}
      />
    );
  }

  return (
    <div className="bg-surface border border-line rounded-xl overflow-hidden shadow-xs relative">
      {isRefreshing && (
        <div className="absolute top-0 left-0 right-0 h-0.5 bg-brand/30 overflow-hidden z-20">
          <div className="h-full w-1/3 bg-brand animate-pulse" />
        </div>
      )}
      <div className="overflow-x-auto max-h-[68vh]">
        <table className="w-full border-collapse text-xs">
          <thead className="sticky top-0 z-10 bg-surface-subtle/95 backdrop-blur-xs border-b border-line text-[11px] font-semibold uppercase tracking-wider text-ink-muted">
            <tr>
              {columns.map((col) => (
                <th
                  key={col.key}
                  style={col.width ? { width: col.width } : undefined}
                  className={`py-2.5 px-3.5 whitespace-nowrap ${alignClass(col.align)}`}
                >
                  {col.header}
                </th>
              ))}
            </tr>
          </thead>
          <tbody className="divide-y divide-line text-ink-secondary">
            {data.map((row, index) => {
              const clickable = Boolean(onRowClick);
              return (
                <tr
                  key={keyExtractor(row, index)}
                  onClick={clickable ? () => onRowClick?.(row) : undefined}
                  tabIndex={clickable ? 0 : undefined}
                  onKeyDown={
                    clickable
                      ? (e) => {
                          if (e.key === 'Enter' || e.key === ' ') {
                            e.preventDefault();
                            onRowClick?.(row);
                          }
                        }
                      : undefined
                  }
                  className={`transition-colors ${
                    clickable
                      ? 'cursor-pointer hover:bg-surface-hover/70 focus:outline-none focus:bg-surface-hover/70'
                      : 'hover:bg-surface-hover/40'
                  }`}
                >
                  {columns.map((col) => (
                    <td
                      key={col.key}
                      className={`py-2.5 px-3.5 align-middle ${alignClass(col.align)}`}
                    >
                      {col.render(row)}
                    </td>
                  ))}
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
      {footer && (
        <div className="border-t border-line px-4 py-2.5 bg-surface-subtle/40">{footer}</div>
      )}
    </div>
  );
}
