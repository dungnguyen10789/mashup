import {
  CallHandler,
  ExecutionContext,
  HttpException,
  HttpStatus,
  Injectable,
  NestInterceptor,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { Request } from 'express';
import { Observable } from 'rxjs';

import { RATE_LIMIT_KEY, RateLimitOptions } from '../decorator/rate-limit.decorator';

interface RateLimitStoreEntry {
  count: number;
  resetTime: number;
}

type RateLimitStore = Record<string, RateLimitStoreEntry>;

@Injectable()
export class RateLimitInterceptor implements NestInterceptor {
  private readonly store: RateLimitStore = {};

  constructor(private readonly reflector: Reflector) {}

  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    const rateLimitOptions = this.reflector.get<RateLimitOptions | undefined>(
      RATE_LIMIT_KEY,
      context.getHandler(),
    );

    if (!rateLimitOptions) {
      return next.handle();
    }

    const request = context.switchToHttp().getRequest<Request>();
    const key = this.getKey(request);
    const now = Date.now();

    const entry = this.store[key];

    // Clean up expired entries
    if (entry && entry.resetTime < now) {
      delete this.store[key];
    }

    const current: RateLimitStoreEntry = this.store[key] ?? {
      count: 0,
      resetTime: now + rateLimitOptions.windowMs,
    };

    current.count += 1;
    this.store[key] = current;

    if (current.count > rateLimitOptions.max) {
      const retryAfter = Math.ceil((current.resetTime - now) / 1000);

      throw new HttpException(
        {
          statusCode: HttpStatus.TOO_MANY_REQUESTS,
          message:
            rateLimitOptions.message ?? 'Too many requests. Please try again later.',
          retryAfter,
        },
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    return next.handle();
  }

  private getKey(request: Request): string {
    const ip = (request.ip || request.socket.remoteAddress || 'unknown') as string;
    const userId = ((request as any).userId as string | undefined) ?? 'anonymous';
    return `${ip}:${userId}:${request.path}`;
  }
}
