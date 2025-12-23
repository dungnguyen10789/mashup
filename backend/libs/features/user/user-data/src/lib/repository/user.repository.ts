import { InjectRepository } from '@nestjs/typeorm';
import { User , UserRepositoryProtocol } from '@user-domain';
import { Repository } from 'typeorm';

import { UserOrmEntity } from '../entity/user.orm-entity';
import { UserMapper } from '../mapper/user.mapper';

export class UserRepository implements UserRepositoryProtocol {
  constructor(
    @InjectRepository(UserOrmEntity)
    private readonly repo: Repository<UserOrmEntity>,
  ) {}

  async findByUsername(username: string): Promise<User | null> {
    const entity = await this.repo.findOne({ where: { username } });
    return entity ? UserMapper.toDomain(entity) : null;
  }
}
