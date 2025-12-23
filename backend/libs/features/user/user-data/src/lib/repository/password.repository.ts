import { InjectRepository } from '@nestjs/typeorm';
import { UserId } from '@core-domain';
import { Password , PasswordRepositoryProtocol } from '@user-domain';
import { Repository } from 'typeorm';

import { PasswordOrmEntity } from '../entity/password.orm-entity';
import { PasswordMapper } from '../mapper/password.mapper';

export class PasswordRepository implements PasswordRepositoryProtocol {
  constructor(
    @InjectRepository(PasswordOrmEntity)
    private readonly repo: Repository<PasswordOrmEntity>,
  ) {}

  async findByUserId(userId: UserId): Promise<Password | null> {
    const entity = await this.repo.findOne({ where: { userId: userId.value } });
    return entity ? PasswordMapper.toDomain(entity) : null;
  }
}
