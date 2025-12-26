import {
  CanActivate,
  ExecutionContext,
  Inject,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { TokenPayload, TokenServiceProtocol } from '@auth-domain';
import { Request } from 'express';

@Injectable()
export class AuthGuard implements CanActivate {
  // Temporary hard-coded excluded paths; can be moved to config later
  private readonly excludedPaths: string[] = ['/auth/login', '/auth/refresh-token'];

  constructor(
    @Inject('TokenServiceProtocol')
    private readonly tokenService: TokenServiceProtocol,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<Request>();

    const isExcluded = this.excludedPaths.some((path) =>
      request.url.includes(path),
    );
    if (isExcluded) {
      return true;
    }

    const rawToken = this.extractRawToken(
      request.headers['authorization'] as string | undefined,
    );

    try {
      const payload = await this.tokenService.verifyAccessToken(rawToken);
      (request as any).userId = (payload as TokenPayload).userId;
      return true;
    } catch {
      throw new UnauthorizedException('Invalid access token');
    }
  }

  private extractRawToken(authHeader?: string): string {
    if (!authHeader) {
      throw new UnauthorizedException('Missing Authorization header');
    }

    const [type, token] = authHeader.split(' ');
    if (type !== 'Bearer' || !token) {
      throw new UnauthorizedException('Invalid Authorization header');
    }

    return token;
  }
}
