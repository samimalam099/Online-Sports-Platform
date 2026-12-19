import React from 'react';
import { Inbox } from 'lucide-react';

interface EmptyStateProps {
  title?: string;
  description?: string;
  action?: React.ReactNode;
  icon?: React.ReactNode;
}

export const EmptyState: React.FC<EmptyStateProps> = ({
  title = 'No records found',
  description = 'There are no items matching your criteria or currently available.',
  action,
  icon = <Inbox className="w-7 h-7 text-ink-muted" />,
}) => {
  return (
    <div className="flex flex-col items-center justify-center p-10 text-center bg-surface border border-dashed border-line-strong rounded-xl">
      <div className="p-2.5 bg-surface-subtle border border-line rounded-xl mb-3">{icon}</div>
      <h4 className="text-sm font-semibold text-ink-primary">{title}</h4>
      <p className="text-xs text-ink-muted max-w-sm mt-1 mb-4">{description}</p>
      {action && <div>{action}</div>}
    </div>
  );
};
