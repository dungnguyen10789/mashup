import { Column, Entity, Index, PrimaryGeneratedColumn } from 'typeorm';

@Entity('users')
export class UserOrmEntity {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Index('IDX_USER_USERNAME')
  @Column({
    unique: true,
    type: 'varchar',
  })
  username!: string;

  @Index('IDX_USER_EMAIL')
  @Column({
    unique: true,
    type: 'varchar',
  })
  email!: string;

  @Column({
    type: 'varchar',
    name: 'full_name',
  })
  fullName!: string;

  @Column({
    type: 'smallint',
    width: 1,
    nullable: true,
  })
  gender?: number;

  @Index('IDX_USER_IS_DELETED')
  @Column({
    default: false,
    type: 'boolean',
    name: 'is_deleted',
  })
  isDeleted!: boolean;

  @Column({
    type: 'varchar',
    length: 6,
    nullable: true,
    name: 'activation_code',
  })
  activationCode?: string;

  @Column({
    type: 'timestamp',
    nullable: true,
    name: 'activation_code_expires_at',
  })
  activationCodeExpiresAt?: Date;

  @Column({
    type: 'timestamp',
    name: 'created_at',
  })
  createdAt!: Date;

  @Column({
    type: 'timestamp',
    name: 'updated_at',
  })
  updatedAt!: Date;
}
