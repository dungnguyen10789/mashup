import { Token } from '@core-domain';

export type TokenPayload = {
  userId: string;
};

export interface TokenServiceProtocol {
  issueAccessToken(payload: TokenPayload): Promise<Token>;
  issueRefreshToken(payload: TokenPayload): Promise<Token>;
  verifyAccessToken(rawToken: string): Promise<TokenPayload>;
}
