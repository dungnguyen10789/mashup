import { Injectable, NestMiddleware } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { Request, Response, NextFunction } from 'express';

@Injectable()
export class RequestTrackingMiddleware implements NestMiddleware {
  use(req: Request, _res: Response, next: NextFunction): void {
    // If client did not send X-Request-ID, generate one
    const existingId = (req.headers['x-request-id'] as string | undefined) ?? undefined;
    const requestId = existingId ?? randomUUID();

    // Normalize header so downstream (interceptors, logs) can rely on it
    req.headers['x-request-id'] = requestId;

    next();
  }
}
