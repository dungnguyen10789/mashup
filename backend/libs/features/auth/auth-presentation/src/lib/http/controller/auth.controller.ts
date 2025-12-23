import { Body, Controller, Post, Req } from '@nestjs/common';
import { LoginUseCase } from '@auth-domain';
import { Request } from 'express';

import { LoginRequestDto, LoginResponseDto } from '../dto/login.dto';

@Controller('auth')
export class AuthController {
  constructor(private readonly loginUseCase: LoginUseCase) {}

  @Post('login')
  async login(
    @Body() dto: LoginRequestDto,
    @Req() req: Request,
  ): Promise<LoginResponseDto> {
    const deviceIdHeader = req.headers['x-device-id'] as string | undefined;

    const tokens = await this.loginUseCase.execute({
      username: dto.username,
      password: dto.password,
      userAgent: dto.userAgent ?? req.headers['user-agent'],
      ipAddress: dto.ipAddress ?? (req.ip as string | undefined),
      deviceId: dto.deviceId ?? deviceIdHeader,
    });

    return {
      accessToken: tokens.accessToken.value,
      refreshToken: tokens.refreshToken.value,
    };
  }
}
