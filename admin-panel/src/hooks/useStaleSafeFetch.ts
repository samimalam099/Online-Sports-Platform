import { useCallback, useEffect, useRef, useState } from 'react';

interface StaleSafeState<T> {
  data: T | null;
  loading: boolean;
  isRefreshing: boolean;
  error: string | null;
  refresh: () => Promise<void>;
  setData: React.Dispatch<React.SetStateAction<T | null>>;
}

/**
 * Executes an async fetcher with:
 * - Automatic AbortController cancellation of obsolete in-flight requests
 * - Stale-response protection via monotonic request ID
 * - Background revalidation (`isRefreshing`) that preserves existing `data`
 */
export function useStaleSafeFetch<T>(
  fetcher: (signal: AbortSignal) => Promise<T>,
  deps: React.DependencyList,
): StaleSafeState<T> {
  const [data, setData] = useState<T | null>(null);
  const [loading, setLoading] = useState(true);
  const [isRefreshing, setIsRefreshing] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const requestIdRef = useRef(0);
  const abortRef = useRef<AbortController | null>(null);
  const hasDataRef = useRef(false);

  const run = useCallback(async () => {
    abortRef.current?.abort();
    const controller = new AbortController();
    abortRef.current = controller;
    const reqId = ++requestIdRef.current;

    if (hasDataRef.current) {
      setIsRefreshing(true);
    } else {
      setLoading(true);
    }
    setError(null);

    try {
      const result = await fetcher(controller.signal);
      if (reqId !== requestIdRef.current || controller.signal.aborted) return;
      hasDataRef.current = true;
      setData(result);
    } catch (err: any) {
      if (reqId !== requestIdRef.current || controller.signal.aborted || err?.name === 'CanceledError' || err?.name === 'AbortError') {
        return;
      }
      setError(err?.response?.data?.message || err?.message || 'Failed to load data.');
    } finally {
      if (reqId === requestIdRef.current) {
        setLoading(false);
        setIsRefreshing(false);
      }
    }
  }, deps); // eslint-disable-line react-hooks/exhaustive-deps

  useEffect(() => {
    run();
    return () => {
      abortRef.current?.abort();
    };
  }, [run]);

  return { data, loading, isRefreshing, error, refresh: run, setData };
}
