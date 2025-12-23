import { Inject, Injectable } from '@nestjs/common';
import { TokenPayload, TokenServiceProtocol } from '@auth-domain';
import { EnvServiceProtocol, Token } from '@core-domain';
import { sign } from 'jsonwebtoken';

@Injectable()
export class JwtTokenService implements TokenServiceProtocol {
  constructor(
    @Inject('EnvServiceProtocol')
    private readonly env: EnvServiceProtocol) {}

  async issueAccessToken(payload: TokenPayload): Promise<Token> {
    const { secret, accessTokenLifetime } = this.env.get('jwt');
    const signOptions: object = { expiresIn: accessTokenLifetime }
    const token = sign(payload, secret, signOptions);
    return Token.create(token);
  }

  async issueRefreshToken(payload: TokenPayload): Promise<Token> {
    const { refreshTokenSecret, refreshTokenLifetime } = this.env.get('jwt');
    const signOptions: object = { expiresIn: refreshTokenLifetime }
    const token = sign(payload, refreshTokenSecret, signOptions);
    return Token.create(token);
  }
}
