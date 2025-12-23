import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { JwtTokenService , RefreshTokenOrmEntity , RefreshTokenRepository } from '@auth-data';
import { LoginUseCase } from '@auth-domain';
import { AuthController } from '@auth-presentation';
import { BcryptHashService, EnvService, TypeOrmTransactionManager } from '@core-infra';
import { PasswordOrmEntity, PasswordRepository , UserOrmEntity, UserRepository } from '@user-data';

@Module({
  imports: [
    TypeOrmModule.forFeature([
      UserOrmEntity,
      PasswordOrmEntity,
      RefreshTokenOrmEntity,
    ]),
  ],
  controllers: [AuthController],
  providers: [
    // Assembled use case
    {
      provide: LoginUseCase,
      useFactory: (
        userRepo,
        passwordRepo,
        hashService,
        tokenService,
        refreshTokenRepo,
        txManager,
      ) =>
        new LoginUseCase(
          userRepo,
          passwordRepo,
          hashService,
          tokenService,
          refreshTokenRepo,
          txManager,
        ),
      inject: [
        'UserRepositoryProtocol',
        'PasswordRepositoryProtocol',
        'HashServiceProtocol',
        'TokenServiceProtocol',
        'RefreshTokenRepositoryProtocol',
        'TransactionManagerProtocol',
      ],
    },
    // User + password repos
    UserRepository,
    PasswordRepository,
    RefreshTokenRepository,
    // Hash + token + transaction manager
    BcryptHashService,
    JwtTokenService,
    TypeOrmTransactionManager,
    EnvService,
    // Interface-based injection tokens (optional, for clarity)
    { provide: 'EnvServiceProtocol', useExisting: EnvService },
    { provide: 'UserRepositoryProtocol', useExisting: UserRepository },
    { provide: 'PasswordRepositoryProtocol', useExisting: PasswordRepository },
    { provide: 'RefreshTokenRepositoryProtocol', useExisting: RefreshTokenRepository },
    { provide: 'HashServiceProtocol', useExisting: BcryptHashService },
    { provide: 'TokenServiceProtocol', useExisting: JwtTokenService },
    { provide: 'TransactionManagerProtocol', useExisting: TypeOrmTransactionManager },
  ],
})
export class AuthModule {}
