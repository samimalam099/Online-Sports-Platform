import { NestFactory } from '@nestjs/core';
import { ValidationPipe, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { AppModule } from './app.module';
import { HttpExceptionFilter } from './common/filters/http-exception.filter';
import { TransformInterceptor } from './common/interceptors/transform.interceptor';

import { execSync } from 'child_process';
import { join } from 'path';
import * as fs from 'fs';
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

  const app = await NestFactory.create(AppModule);

  const configService = app.get(ConfigService);
  const port = configService.get<number>('PORT', 3000);

  // Fail-fast Environment Configuration Check
  const accessSecret = configService.get<string>('JWT_ACCESS_SECRET');
  const refreshSecret = configService.get<string>('JWT_REFRESH_SECRET');

  if (!accessSecret || !refreshSecret) {
    logger.error('FATAL CONFIGURATION ERROR: JWT_ACCESS_SECRET or JWT_REFRESH_SECRET is missing from environment.');
    process.exit(1);
  }

  // Enable CORS with full cross-origin preflight support
  app.enableCors({
    origin: true,
    methods: 'GET,HEAD,PUT,PATCH,POST,DELETE,OPTIONS',
    allowedHeaders: ['Content-Type', 'Accept', 'Authorization', 'X-Requested-With', 'clienteventid', 'x-client-id'],
    credentials: true,
    optionsSuccessStatus: 200,
  });

  // Serve static uploaded files
  const uploadPath = join(process.cwd(), 'uploads');
  if (!fs.existsSync(uploadPath)) {
    fs.mkdirSync(uploadPath, { recursive: true });
  }
  app.use('/uploads', express.static(uploadPath));

  // Set global API prefix
  app.setGlobalPrefix('api/v1');

  // Configure Swagger API Documentation at /api/docs
  const swaggerConfig = new DocumentBuilder()
    .setTitle('Playxera Online Sports Platform API')
    .setDescription('Comprehensive REST API documentation for Playxera backend')
    .setVersion('1.0')
    .addBearerAuth()
    .build();

  const document = SwaggerModule.createDocument(app, swaggerConfig);
  SwaggerModule.setup('api/docs', app, document);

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
