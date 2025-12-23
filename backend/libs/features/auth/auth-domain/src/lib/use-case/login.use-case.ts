import { HashServiceProtocol , TransactionManagerProtocol , UseCaseProtocol } from '@core-domain';
import { PasswordRepositoryProtocol , UserRepositoryProtocol } from '@user-domain';

import { Tokens } from '../entity/tokens.entity';
import { RefreshTokenRepositoryProtocol } from '../port/refresh-token-repository.protocol';
import { TokenServiceProtocol } from '../port/token-service.protocol';

export type LoginInput = {
  username: string;
  password: string;
  userAgent?: string;
  ipAddress?: string;
  deviceId?: string;
};

export type LoginOutput = Tokens;

export class LoginUseCase
  implements UseCaseProtocol<LoginInput, LoginOutput>
{
  constructor(
    private readonly userRepo: UserRepositoryProtocol,
    private readonly passwordRepo: PasswordRepositoryProtocol,
    private readonly hashService: HashServiceProtocol,
    private readonly tokenService: TokenServiceProtocol,
    private readonly refreshTokenRepo: RefreshTokenRepositoryProtocol,
    private readonly txManager: TransactionManagerProtocol,
  ) {}

  async execute(input: LoginInput): Promise<LoginOutput> {
    return this.txManager.withTransaction(async () => {
      const user = await this.userRepo.findByUsername(input.username);
      if (!user || user.isDeleted) {
        throw new Error('InvalidCredentials');
      }

      const password = await this.passwordRepo.findByUserId(user.id);
      if (!password) {
        throw new Error('InvalidCredentials');
      }

      const ok = await this.hashService.compare(
        input.password,
        password.hash.value,
      );
      if (!ok) {
        throw new Error('InvalidCredentials');
      }

      const payload = { userId: user.id.value };
      const accessToken = await this.tokenService.issueAccessToken(payload);
      const refreshToken = await this.tokenService.issueRefreshToken(payload);

      const tokens = new Tokens(
        user.id,
        accessToken,
        refreshToken,
        undefined,
        undefined,
        input.userAgent,
        input.ipAddress,
        input.deviceId,
      );

      await this.refreshTokenRepo.save(tokens);

      return tokens;
    });
  }
}
