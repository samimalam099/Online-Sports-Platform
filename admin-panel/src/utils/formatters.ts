export const formatDate = (dateStr?: string | null) => {
  if (!dateStr) return 'N/A';
  return new Date(dateStr).toLocaleDateString('en-IN', {
    year: 'numeric',
    month: 'short',
    day: 'numeric',
  });
};

export const formatDateTime = (dateStr?: string | null) => {
  if (!dateStr) return 'N/A';
  return new Date(dateStr).toLocaleString('en-IN', {
    year: 'numeric',
    month: 'short',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  });
};

export const formatRole = (role?: string) => {
  if (!role) return 'USER';
  return role.toUpperCase();
};

/**
 * Formats an amount in Indian Rupees (₹) with en-IN digit grouping.
 * Distinguishes unavailable data (null/undefined/NaN) from genuine zero (₹0.00).
 */
export const formatINR = (
  amount?: number | string | null,
  options: { decimals?: number; unavailableText?: string } = {},
): string => {
  const { decimals = 2, unavailableText = 'Unavailable' } = options;
  if (amount === null || amount === undefined || amount === '') {
    return unavailableText;
  }
  const num = typeof amount === 'string' ? Number(amount) : amount;
  if (!Number.isFinite(num)) {
    return unavailableText;
  }
  return `₹${num.toLocaleString('en-IN', {
    minimumFractionDigits: decimals,
    maximumFractionDigits: decimals,
  })}`;
};

/**
 * Formats a numeric count, distinguishing unavailable (null/undefined) from genuine 0.
 */
export const formatCount = (value?: number | null, unavailableText = 'Unavailable'): string => {
  if (value === null || value === undefined || !Number.isFinite(value)) {
    return unavailableText;
  }
  return value.toLocaleString('en-IN');
};
