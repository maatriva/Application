import rateLimit from 'express-rate-limit';
import { env } from '../config/env';

/**
 * General API Rate Limiter
 * Prevents HTTP flood attacks across normal application routes while skipping health probes.
 */
export const generalApiLimiter = rateLimit({
  windowMs: env.API_RATE_LIMIT_WINDOW_MS,
  max: env.API_RATE_LIMIT_MAX,
  standardHeaders: true,
  legacyHeaders: false,
  skip: (req) => req.path === '/health' || req.path === '/api/health' || req.originalUrl === '/health',
  message: {
    success: false,
    message: 'Too many requests. Please try again later.',
  },
  statusCode: 429,
});

/**
 * Strict Authentication Rate Limiter
 * Counts failed attempts only (skipSuccessfulRequests: true) so multi-device
 * development/shared networks do not get locked out by valid logins.
 */
export const authLimiter = rateLimit({
  windowMs: env.AUTH_RATE_LIMIT_WINDOW_MS,
  max: env.AUTH_RATE_LIMIT_MAX,
  skipSuccessfulRequests: true,
  standardHeaders: true,
  legacyHeaders: false,
  message: {
    success: false,
    message: 'Too many authentication attempts. Please try again later.',
  },
  statusCode: 429,
});

/**
 * Dedicated Token Refresh Rate Limiter
 * Keeps automatic JWT refreshes isolated from the failed-login brute-force budget.
 */
export const refreshLimiter = rateLimit({
  windowMs: env.AUTH_RATE_LIMIT_WINDOW_MS,
  max: Math.max(env.AUTH_RATE_LIMIT_MAX * 8, 120),
  skipSuccessfulRequests: true,
  standardHeaders: true,
  legacyHeaders: false,
  message: {
    success: false,
    message: 'Too many session refresh attempts. Please try again later.',
  },
  statusCode: 429,
});
