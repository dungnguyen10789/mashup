import { InjectRepository } from '@nestjs/typeorm';
import { RefreshTokenRepositoryProtocol , Tokens } from '@auth-domain';
import { Token, UserId } from '@core-domain';
import { Repository } from 'typeorm';

import { RefreshTokenMapper } from './refresh-token.mapper';
import { RefreshTokenOrmEntity } from '../entity/refresh-token.orm-entity';

export class RefreshTokenRepository
  implements RefreshTokenRepositoryProtocol
{
  constructor(
    @InjectRepository(RefreshTokenOrmEntity)
    private readonly repo: Repository<RefreshTokenOrmEntity>,
  ) {}

  async save(tokens: Tokens): Promise<void> {
    // Nếu có deviceId, xoá hết refresh token theo deviceId trước khi tạo mới.
    if (tokens.deviceId) {
      await this.repo.delete({ deviceId: tokens.deviceId });
    }

    const entity = new RefreshTokenOrmEntity();

    entity.userId =  tokens.userId.value 
    entity.tokenHash = tokens.refreshToken.value;
    entity.expiresAt = tokens.refreshExpiresAt ?? new Date();
    entity.userAgent = tokens.userAgent;
    entity.ipAddress = tokens.ipAddress;
    entity.deviceId = tokens.deviceId;

    await this.repo.save(entity);
  }

  async findByToken(refreshToken: Token): Promise<Tokens | null> {
    const entity = await this.repo.findOne({
      where: { tokenHash: refreshToken.value },
    });
    return entity ? RefreshTokenMapper.toDomain(entity) : null;
  }

  async revoke(refreshToken: Token): Promise<void> {
    await this.repo.delete({ tokenHash: refreshToken.value });
  }

  async revokeByUser(userId: UserId): Promise<void> {
    await this.repo.delete({ userId: userId.value });
  }
}
