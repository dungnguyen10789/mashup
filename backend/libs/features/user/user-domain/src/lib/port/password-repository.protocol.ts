import { UserId } from '@core-domain';

import { Password } from '../entity/password.entity';

export interface PasswordRepositoryProtocol {
  findByUserId(userId: UserId): Promise<Password | null>;
}
