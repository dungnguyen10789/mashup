import { BaseEntity } from '@core-domain';
import { UserId, Email } from '@core-domain';

export enum Gender {
  Male = 0,
  Female = 1,
}

// Pure domain User aggregate.
// Không biết gì về ORM, Swagger hay NestJS.
export class User extends BaseEntity<UserId> {
  constructor(
    id: UserId,
    createdAt: Date,
    updatedAt: Date,
    public readonly username: string,
    public readonly email: Email,
    public readonly fullName: string,
    public readonly gender?: Gender,
    public readonly isDeleted = false,
    public readonly activationCode?: string,
    public readonly activationCodeExpiresAt?: Date,
  ) {
    super(id, createdAt, updatedAt);
  }
}
