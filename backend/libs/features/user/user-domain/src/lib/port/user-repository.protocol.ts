import { User } from '../entity/user.entity';

export interface UserRepositoryProtocol {
  findByUsername(username: string): Promise<User | null>;
}
