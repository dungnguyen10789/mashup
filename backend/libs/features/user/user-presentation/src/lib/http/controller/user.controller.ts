import { Body, Controller, Get, Post, Req } from '@nestjs/common';
import { LoginUseCase } from '@auth-domain';
import { Request } from 'express';

@Controller('users')
export class UserController {
  constructor(private readonly loginUseCase: LoginUseCase) {}

  @Get('me')
  async getMyProfile(
  ): Promise<boolean> {
    return true
  }
}
