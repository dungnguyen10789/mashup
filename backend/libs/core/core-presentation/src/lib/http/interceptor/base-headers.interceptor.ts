import { CallHandler, ExecutionContext, Injectable, NestInterceptor } from '@nestjs/common';
import { HeadersMetadata } from '@core-domain';
import { Observable } from 'rxjs';

@Injectable()
export class BaseHeadersInterceptor implements NestInterceptor {
  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    const httpCtx = context.switchToHttp();
    const req = httpCtx.getRequest();

    const headers = req.headers || {};

    const metadata: HeadersMetadata = {
      requestId: (headers['x-request-id'] as string) ?? undefined,
      userAgent: (headers['user-agent'] as string) ?? undefined,
      acceptLanguage: (headers['accept-language'] as string) ?? undefined,
      deviceId: (headers['x-device-id'] as string) ?? undefined,
      userIdHeader: (headers['x-user-id'] as string) ?? undefined,
      ipAddress: (req.ip as string | undefined) ?? undefined,
    };

    req.headersMetadata = metadata;

    return next.handle();
  }
}
