import { Token, UserId } from '@core-domain';

// Domain representation of an issued token pair (access + refresh)
// for a given user and client context.
export class Tokens {
  constructor(
    public readonly userId: UserId,
    public readonly accessToken: Token,
    public readonly refreshToken: Token,
    public readonly expiresAt?: Date,
    public readonly refreshExpiresAt?: Date,
    public readonly userAgent?: string,
    public readonly ipAddress?: string,
    public readonly deviceId?: string,
  ) {}
}
