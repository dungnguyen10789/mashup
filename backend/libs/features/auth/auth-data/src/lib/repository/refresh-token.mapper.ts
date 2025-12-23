import { Tokens } from '@auth-domain';
import { Token, UserId } from '@core-domain';

import { RefreshTokenOrmEntity } from '../entity/refresh-token.orm-entity';

export const RefreshTokenMapper = {
  toDomain(entity: RefreshTokenOrmEntity): Tokens {
    return new Tokens(
      UserId.create(entity.userId),
      Token.create(''),
      Token.create(entity.tokenHash),
      undefined,
      entity.expiresAt,
      entity.userAgent,
      entity.ipAddress,
      entity.deviceId,
    );
  },
};
