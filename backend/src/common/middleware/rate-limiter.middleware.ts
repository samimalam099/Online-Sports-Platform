import { Request, Response, NextFunction } from 'express';

interface RateLimitRecord {
  count: number;
  resetTime: number;
}

const clientIpStore = new Map<string, RateLimitRecord>();

// Periodic cleanup every 2 minutes to prevent memory growth
setInterval(() => {
  const now = Date.now();
  for (const [key, record] of clientIpStore.entries()) {
    if (record.resetTime < now) {
      clientIpStore.delete(key);
    }
  }
}, 2 * 60 * 1000).unref();

export function rateLimiterMiddleware(req: Request, res: Response, next: NextFunction) {
  // Extract client IP (handling reverse proxies & load balancers)
  const forwardedFor = req.headers['x-forwarded-for'];
  const clientIp = (
    typeof forwardedFor === 'string'
      ? forwardedFor.split(',')[0].trim()
      : req.socket?.remoteAddress || 'unknown-client'
  );

  const path = req.path || req.url || '';
  const isAuthRoute = path.includes('/auth/login') || path.includes('/auth/send-otp') || path.includes('/auth/verify-otp');

  const maxRequests = isAuthRoute ? 15 : 120; // 15 req/min for sensitive auth, 120 req/min for general API
  const windowMs = 60 * 1000; // 1 minute window

  const storeKey = `${clientIp}:${isAuthRoute ? 'auth' : 'general'}`;
  const now = Date.now();
  const existing = clientIpStore.get(storeKey);

  if (!existing || existing.resetTime < now) {
    clientIpStore.set(storeKey, { count: 1, resetTime: now + windowMs });
    return next();
  }

  existing.count += 1;

  if (existing.count > maxRequests) {
    const retryAfterSeconds = Math.max(1, Math.ceil((existing.resetTime - now) / 1000));
    res.setHeader('Retry-After', retryAfterSeconds);
    return res.status(429).json({
      success: false,
      statusCode: 429,
      message: 'Too many requests. Please slow down and try again later.',
      retryAfterSeconds,
      timestamp: new Date().toISOString(),
    });
  }

  next();
}
