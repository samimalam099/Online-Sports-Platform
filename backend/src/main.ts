import * as fs from 'fs';
import { join, resolve } from 'path';

// Load unified root `.env` before Nest modules evaluate top-level `process.env`.
try {
  // eslint-disable-next-line @typescript-eslint/no-var-requires
  const dotenv = require('dotenv');
  for (const candidate of [
    resolve(process.cwd(), '../.env'),
    resolve(process.cwd(), '.env'),
    resolve(__dirname, '../../.env'),
    resolve(__dirname, '../../../.env'),
  ]) {
    if (fs.existsSync(candidate)) {
      dotenv.config({ path: candidate });
      break;
    }
  }
} catch (_) {}

import { NestFactory } from '@nestjs/core';
import { ValidationPipe, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { AppModule } from './app.module';
import { HttpExceptionFilter } from './common/filters/http-exception.filter';
import { TransformInterceptor } from './common/interceptors/transform.interceptor';
import { rateLimiterMiddleware } from './common/middleware/rate-limiter.middleware';

import { execSync } from 'child_process';
import * as express from 'express';

function ensurePortAvailable(port: number, logger: Logger) {
  if (process.platform === 'win32') {
    try {
      const output = execSync(`netstat -ano | findstr :${port}`).toString();
      const lines = output.trim().split('\r\n').filter(Boolean);
      for (const line of lines) {
        const parts = line.trim().split(/\s+/);
        const pid = parts[parts.length - 1];
        if (pid && parseInt(pid, 10) !== process.pid && parseInt(pid, 10) > 0) {
          logger.warn(`Port ${port} listener detected on PID ${pid}.`);
        }
      }
    } catch (_) {
      // Port is available
    }
  }
}

async function bootstrap() {
  const logger = new Logger('Bootstrap');
  ensurePortAvailable(3000, logger);

  const app = await NestFactory.create(AppModule, { rawBody: true });

  const configService = app.get(ConfigService);
  const port = configService.get<number>('PORT', 3000);

  // Fail-fast Environment Configuration Check
  const accessSecret = configService.get<string>('JWT_ACCESS_SECRET');
  const refreshSecret = configService.get<string>('JWT_REFRESH_SECRET');

  if (!accessSecret || !refreshSecret) {
    logger.error('FATAL CONFIGURATION ERROR: JWT_ACCESS_SECRET or JWT_REFRESH_SECRET is missing from environment.');
    process.exit(1);
  }

  // Trust reverse proxy only when explicitly configured
  if (process.env.TRUST_PROXY === 'true' || process.env.TRUST_PROXY === '1') {
    app.getHttpAdapter().getInstance().set('trust proxy', 1);
  }

  // Security response headers
  app.use((req: any, res: any, next: any) => {
    res.setHeader('X-Content-Type-Options', 'nosniff');
    res.setHeader('X-Frame-Options', 'DENY');
    res.setHeader('Referrer-Policy', 'strict-origin-when-cross-origin');
    res.setHeader('X-XSS-Protection', '0');
    if (process.env.NODE_ENV === 'production') {
      res.setHeader('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');
    }
    next();
  });

  // Enable CORS with secure origin validation
  const isDev = (process.env.NODE_ENV || 'development') === 'development';
  const configuredCorsOrigins = configService.get<string>('CORS_ORIGIN', '');
  const allowedOriginsList = configuredCorsOrigins
    ? configuredCorsOrigins.split(',').map((o) => o.trim()).filter(Boolean)
    : [];

  app.enableCors({
    origin: (requestOrigin, callback) => {
      // Allow requests with no origin (mobile apps, curl, native clients)
      if (!requestOrigin || isDev) {
        return callback(null, true);
      }
      // Allow local development only in non-production environments
      if (!isDev && process.env.NODE_ENV !== 'production' && /^https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(requestOrigin)) {
        return callback(null, true);
      }
      // Allow HTTPS playxera.in subdomains & apex domain in production
      if (/^https:\/\/([a-z0-9-]+\.)*playxera\.in$/.test(requestOrigin)) {
        return callback(null, true);
      }
      if (allowedOriginsList.includes(requestOrigin)) {
        return callback(null, true);
      }
      return callback(null, false);
    },
    methods: 'GET,HEAD,PUT,PATCH,POST,DELETE,OPTIONS',
    allowedHeaders: [
      'Content-Type',
      'Accept',
      'Authorization',
      'X-Requested-With',
      'clienteventid',
      'x-client-id',
      'x-user-id',
      'baggage',
      'sentry-trace',
    ],
    exposedHeaders: ['Content-Disposition'],
    credentials: true,
    optionsSuccessStatus: 200,
  });

  // Allow 10MB raw photos encoded as base64 (~13.3MB payload) beyond Express's 100kb default
  app.use(express.json({ limit: '20mb' }));
  app.use(express.urlencoded({ extended: true, limit: '20mb' }));

  // Serve static uploaded files
  const uploadPath = join(process.cwd(), 'uploads');
  if (!fs.existsSync(uploadPath)) {
    fs.mkdirSync(uploadPath, { recursive: true });
  }
  app.use('/uploads', express.static(uploadPath, {
    setHeaders: (res) => {
      res.setHeader('X-Content-Type-Options', 'nosniff');
      res.setHeader('Content-Disposition', 'inline');
    },
  }));

  // Serve static sport icons & public assets
  const publicPath = join(process.cwd(), 'public');
  if (!fs.existsSync(publicPath)) {
    fs.mkdirSync(publicPath, { recursive: true });
  }
  app.use('/public', express.static(publicPath));

  // Apply security rate limiting across all incoming requests
  app.use(rateLimiterMiddleware);

  // Real-time HTTP Request & API Activity Logger (PM2 & server logs)
  const httpLogger = new Logger('HTTP');
  app.use((req: any, res: any, next: any) => {
    const { method, url, ip } = req;
    const userAgent = req.headers['user-agent'] || 'Unknown-Client';
    const startTime = Date.now();

    res.on('finish', () => {
      const { statusCode } = res;
      const duration = Date.now() - startTime;
      const logMessage = `[${method}] ${url} -> ${statusCode} (${duration}ms) | IP: ${ip} | UA: ${userAgent}`;

      if (statusCode >= 500) {
        httpLogger.error(logMessage);
      } else if (statusCode >= 400) {
        httpLogger.warn(logMessage);
      } else {
        httpLogger.log(logMessage);
      }
    });

    next();
  });

  // URL Normalizer: Rewrite incoming paths without /api/v1 so any client or direct call never 404s, and sanitize duplicate /api/v1/api/v1
  app.use((req: any, res: any, next: any) => {
    let url = req.url || '';
    if (url.includes('/api/v1/api/v1/')) {
      url = url.replace(/\/api\/v1\/api\/v1\//g, '/api/v1/');
      req.url = url;
    }
    if (
      !url.startsWith('/api/v1') &&
      !url.startsWith('/uploads') &&
      !url.startsWith('/public') &&
      !url.startsWith('/api/docs')
    ) {
      if (url.startsWith('/api/')) {
        url = url.replace(/^\/api\//, '/api/v1/');
      } else {
        url = '/api/v1' + (url.startsWith('/') ? url : '/' + url);
      }
      req.url = url;
    }
    next();
  });

  // Set global API prefix
  app.setGlobalPrefix('api/v1');

  // Configure Swagger API Documentation at /api/docs
  const swaggerConfig = new DocumentBuilder()
    .setTitle('Playxera Online Sports Platform API')
    .setDescription('Comprehensive REST API documentation for Playxera backend')
    .setVersion('1.0')
    .addBearerAuth()
    .build();

  const enableSwagger = isDev || configService.get<string>('ENABLE_SWAGGER', 'false') === 'true';
  if (enableSwagger) {
    const document = SwaggerModule.createDocument(app, swaggerConfig);
    SwaggerModule.setup('api/docs', app, document);
  }

  // Enable global validation pipe
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
      forbidNonWhitelisted: false,
    }),
  );

  // Enable global filters and interceptors
  app.useGlobalFilters(new HttpExceptionFilter());
  app.useGlobalInterceptors(new TransformInterceptor());

  // Enable graceful shutdown hooks
  app.enableShutdownHooks();

  try {
    await app.listen(port, '0.0.0.0');
    logger.log(`Playxera Backend running on port ${port} (0.0.0.0) with API prefix /api/v1`);
    logger.log(`Swagger OpenAPI Documentation available at http://localhost:${port}/api/docs`);
  } catch (err: any) {
    if (err && err.code === 'EADDRINUSE') {
      logger.error(`Port ${port} is already in use by another process. Free port ${port} or terminate existing Node instances.`);
    } else {
      logger.error(`Failed to start server: ${err?.message || err}`);
    }
    process.exit(1);
  }
}

bootstrap();
