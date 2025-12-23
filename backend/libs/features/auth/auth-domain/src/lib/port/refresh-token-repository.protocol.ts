import { Token, UserId } from '@core-domain';

import { Tokens } from '../entity/tokens.entity';

// Abstraction over refresh token storage.
// Auth-domain chỉ làm việc với Tokens + Token/UserId VO, không biết DB.
export interface RefreshTokenRepositoryProtocol {
  save(tokens: Tokens): Promise<void>;

  // Tìm theo refresh token (thường là hash trong infra).
  findByToken(refreshToken: Token): Promise<Tokens | null>;

  // Thu hồi (revoke) một refresh token cụ thể.
  revoke(refreshToken: Token): Promise<void>;

  // Thu hồi tất cả token theo user (ví dụ khi user logout all sessions).
  revokeByUser(userId: UserId): Promise<void>;
}
