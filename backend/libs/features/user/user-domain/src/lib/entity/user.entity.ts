import { BaseEntity, UserId } from '@core-domain';

export class User extends BaseEntity<UserId> {
  constructor(
    id: UserId,
    createdAt: Date,
    updatedAt: Date,
    public readonly email: string,
    // ...
  ) {
    super(id, createdAt, updatedAt);
  }
}