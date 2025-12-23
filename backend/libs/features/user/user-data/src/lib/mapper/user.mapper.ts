import { Email, UserId } from '@core-domain';
import { Gender, User } from '@user-domain';

import { UserOrmEntity } from '../entity/user.orm-entity';

export class UserMapper {
  static toDomain(entity: UserOrmEntity): User {
    return new User(
      UserId.create(entity.id),
      entity.createdAt,
      entity.updatedAt,
      entity.username,
      Email.create(entity.email),
      entity.fullName,
      entity.gender === undefined || entity.gender === null
        ? undefined
        : (entity.gender as Gender),
      entity.isDeleted,
      entity.activationCode ?? undefined,
      entity.activationCodeExpiresAt ?? undefined,
    );
  }
}
