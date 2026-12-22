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

export function rateLimiterMiddleware(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  // Use Express req.ip (respects configured 'trust proxy' setting; ignores spoofed X-Forwarded-For when untrusted)
  const clientIp = req.ip || req.socket?.remoteAddress || 'unknown-client';
  const path = (req.path || req.url || '').toLowerCase();

  let bucket = 'general';
  let maxRequests = 120;
  const windowMs = 60 * 1000;

  if (
    path.includes('/wallet/pin/verify') ||
    path.includes('/wallet/pin/set') ||
    path.includes('/wallet/pin/settings')
  ) {
    bucket = 'wallet-pin';
    maxRequests = 8;
  } else if (
    path.includes('/wallet/withdraw') ||
    path.includes('/wallet/topup') ||
    path.includes('/wallet/pay')
  ) {
    bucket = 'financial';
    maxRequests = 20;
  } else if (
    path.includes('/auth/login') ||
    path.includes('/auth/register') ||
    path.includes('/auth/send-otp') ||
    path.includes('/auth/verify-otp') ||
    path.includes('/auth/forgot-password') ||
    path.includes('/auth/reset-password') ||
    path.includes('/auth/refresh')
  ) {
    bucket = 'auth';
    maxRequests = 15;
  } else if (path.includes('/upload')) {
    bucket = 'upload';
    maxRequests = 20;
  } else if (path.includes('/exports/')) {
    bucket = 'exports';
    maxRequests = 15;
  }

  const storeKey = `${clientIp}:${bucket}`;
  const now = Date.now();
  const existing = clientIpStore.get(storeKey);

  if (!existing || existing.resetTime < now) {
    clientIpStore.set(storeKey, { count: 1, resetTime: now + windowMs });
    return next();
  }

  existing.count += 1;

  if (existing.count > maxRequests) {
    const retryAfterSeconds = Math.max(
      1,
      Math.ceil((existing.resetTime - now) / 1000),
    );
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
