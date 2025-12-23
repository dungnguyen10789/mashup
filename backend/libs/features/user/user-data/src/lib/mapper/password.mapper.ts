import { PasswordHash, UserId } from '@core-domain';
import { Password } from '@user-domain';

import { PasswordOrmEntity } from '../entity/password.orm-entity';

export class PasswordMapper {
  static toDomain(entity: PasswordOrmEntity): Password {
    return new Password(
      entity.id,
      UserId.create(entity.userId),
      PasswordHash.fromHash(entity.hash),
      entity.createdAt,
      entity.updatedAt,
    );
  }
}
