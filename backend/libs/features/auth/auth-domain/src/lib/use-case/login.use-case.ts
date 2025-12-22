import { UseCaseProtocol } from '@core-application';

type LoginInput = { username: string; password: string };
type LoginOutput = { accessToken: string; refreshToken: string };

export class LoginUseCase implements UseCaseProtocol<LoginInput, LoginOutput> {
  async execute(input: LoginInput): Promise<LoginOutput> {
    return { accessToken: '...', refreshToken: '...' };
  }
}