import React from 'react';
import {
  ResponsiveContainer,
  PieChart,
  Pie,
  Cell,
  Tooltip,
  Legend,
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
} from 'recharts';

const COLORS = ['#059669', '#4C92F5', '#FBBF24', '#F87171', '#34D399', '#A78BFA'];

const tooltipStyle: React.CSSProperties = {
  backgroundColor: 'rgb(var(--bg-surface))',
  borderColor: 'rgb(var(--border-default))',
  borderRadius: '8px',
  color: 'rgb(var(--text-primary))',
  fontSize: '12px',
  boxShadow: '0 4px 12px rgba(0, 0, 0, 0.12)',
};

export const PieDistributionChart: React.FC<{ data: { name: string; value: number }[] }> = ({ data }) => {
  if (!data || data.length === 0) {
    return (
      <div className="h-60 flex items-center justify-center text-xs text-ink-muted">
        No distribution data available
      </div>
    );
  }

  return (
    <ResponsiveContainer width="100%" height={260}>
      <PieChart>
        <Pie
          data={data}
          cx="50%"
          cy="45%"
          innerRadius={54}
          outerRadius={80}
          paddingAngle={3}
          dataKey="value"
        >
          {data.map((_, index) => (
            <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
          ))}
        </Pie>
        <Tooltip contentStyle={tooltipStyle} itemStyle={{ color: 'rgb(var(--text-primary))' }} />
        <Legend
          verticalAlign="bottom"
          height={34}
          iconType="circle"
          iconSize={8}
          wrapperStyle={{ fontSize: '11px', color: 'rgb(var(--text-secondary))' }}
        />
      </PieChart>
    </ResponsiveContainer>
  );
};

export const BarActivityChart: React.FC<{ data: { status: string; count: number }[] }> = ({ data }) => {
  if (!data || data.length === 0) {
    return (
      <div className="h-60 flex items-center justify-center text-xs text-ink-muted">
        No match activity data available
      </div>
    );
  }

  return (
    <ResponsiveContainer width="100%" height={260}>
      <BarChart data={data} margin={{ top: 10, right: 10, left: -20, bottom: 0 }}>
        <CartesianGrid strokeDasharray="3 3" stroke="rgb(var(--border-default))" vertical={false} />
        <XAxis dataKey="status" stroke="rgb(var(--text-muted))" fontSize={11} tickLine={false} />
        <YAxis stroke="rgb(var(--text-muted))" fontSize={11} tickLine={false} />
        <Tooltip contentStyle={tooltipStyle} itemStyle={{ color: 'rgb(var(--text-primary))' }} />
        <Bar dataKey="count" fill="rgb(var(--accent-primary))" radius={[5, 5, 0, 0]} />
      </BarChart>
    </ResponsiveContainer>
  );
};

export default { PieDistributionChart, BarActivityChart };
