import {
  Column,
  Entity,
  Index,
  PrimaryGeneratedColumn,
} from 'typeorm';

@Entity('refresh_tokens')
export class RefreshTokenOrmEntity {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({
    type: 'varchar',
    name: 'token_hash',
    unique: true,
  })
  @Index('IDX_REFRESH_TOKEN_HASH')
  tokenHash!: string;

  @Column({
    type: 'timestamp',
    name: 'expires_at',
  })
  expiresAt!: Date;

  @Column({
    type: 'varchar',
    name: 'user_agent',
    nullable: true,
  })
  userAgent?: string;

  @Column({
    type: 'varchar',
    length: 45,
    name: 'ip_address',
    nullable: true,
  })
  ipAddress?: string;

  @Column({
    type: 'varchar',
    length: 64,
    name: 'device_id',
    nullable: true,
  })
  @Index('IDX_REFRESH_TOKEN_DEVICE_ID')
  deviceId?: string;

  @Column({
    type: 'uuid',
    name: 'user_id',
  })
  @Index('IDX_REFRESH_TOKEN_USER_ID')
  userId!: string;
}
