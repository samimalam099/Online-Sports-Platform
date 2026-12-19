import React from 'react';
import { ChevronLeft, ChevronRight } from 'lucide-react';
import { Button } from './Button';

interface PaginationProps {
  page: number;
  totalPages: number;
  total?: number;
  limit?: number;
  onPageChange: (nextPage: number) => void;
}

export const Pagination: React.FC<PaginationProps> = ({
  page,
  totalPages,
  total,
  limit,
  onPageChange,
}) => {
  const safeTotalPages = Math.max(1, totalPages || 1);
  const start = total && limit ? (page - 1) * limit + 1 : null;
  const end = total && limit ? Math.min(page * limit, total) : null;

  return (
    <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 text-xs text-ink-muted">
      <div>
        {total !== undefined && start !== null && end !== null ? (
          <span>
            Showing <span className="font-medium text-ink-primary tabular-nums">{total === 0 ? 0 : start}–{end}</span> of{' '}
            <span className="font-medium text-ink-primary tabular-nums">{total.toLocaleString('en-IN')}</span>
          </span>
        ) : (
          <span>
            Page <span className="font-medium text-ink-primary tabular-nums">{page}</span> of{' '}
            <span className="font-medium text-ink-primary tabular-nums">{safeTotalPages}</span>
          </span>
        )}
      </div>

      <div className="flex items-center gap-1.5">
        <Button
          variant="outline"
          size="sm"
          disabled={page <= 1}
          onClick={() => onPageChange(page - 1)}
          className="gap-1"
        >
          <ChevronLeft className="w-3.5 h-3.5" />
          Previous
        </Button>
        <span className="px-2.5 text-xs font-medium text-ink-secondary tabular-nums">
          {page} / {safeTotalPages}
        </span>
        <Button
          variant="outline"
          size="sm"
          disabled={page >= safeTotalPages}
          onClick={() => onPageChange(page + 1)}
          className="gap-1"
        >
          Next
          <ChevronRight className="w-3.5 h-3.5" />
        </Button>
      </div>
    </div>
  );
};
