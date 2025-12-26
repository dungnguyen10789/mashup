import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { TypeOrmModule } from '@nestjs/typeorm';
import { JwtTokenService, RefreshTokenOrmEntity, RefreshTokenRepository } from '@auth-data';
import { LoginUseCase } from '@auth-domain';
import { AuthController, AuthGuard } from '@auth-presentation';
import { BcryptHashService, EnvService, TypeOrmTransactionManager } from '@core-infra';
import { PasswordOrmEntity, PasswordRepository, UserOrmEntity, UserRepository } from '@user-data';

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
    // Use case
    {
      provide: LoginUseCase,
      useFactory: (
        userRepo: UserRepository,
        passwordRepo: PasswordRepository,
        hashService: BcryptHashService,
        tokenService: JwtTokenService,
        refreshTokenRepo: RefreshTokenRepository,
        txManager: TypeOrmTransactionManager,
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
        UserRepository,
        PasswordRepository,
        BcryptHashService,
        JwtTokenService,
        RefreshTokenRepository,
        TypeOrmTransactionManager,
      ],
    },

    // Repos & services dùng class-based DI
    UserRepository,
    PasswordRepository,
    RefreshTokenRepository,

    BcryptHashService,
    JwtTokenService,
    TypeOrmTransactionManager,

    EnvService,

    { provide: 'EnvServiceProtocol', useExisting: EnvService },
    { provide: 'TokenServiceProtocol', useExisting: JwtTokenService },

    AuthGuard,
    {
      provide: APP_GUARD,
      useClass: AuthGuard,
    },
  ],
  exports: [],
})
export class AuthModule {}