import { BaseEntity } from '@core-domain';
import { UserId, PasswordHash } from '@core-domain';

// Domain representation of a user's password record.
// Does not know about ORM, HTTP, or NestJS.
export class Password extends BaseEntity<string> {
  constructor(
    id: string,
    public readonly userId: UserId,
    public readonly hash: PasswordHash,
    createdAt: Date,
    updatedAt: Date,
  ) {
    super(id, createdAt, updatedAt);
  }
}
