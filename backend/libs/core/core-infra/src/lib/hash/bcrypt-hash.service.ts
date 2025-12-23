import { Injectable } from '@nestjs/common';
import { HashServiceProtocol } from '@core-domain';
import * as bcrypt from 'bcrypt';

@Injectable()
export class BcryptHashService implements HashServiceProtocol {
  private readonly rounds = 10;

  async hash(raw: string): Promise<string> {
    return bcrypt.hash(raw, this.rounds);
  }

  async compare(raw: string, hash: string): Promise<boolean> {
    return bcrypt.compare(raw, hash);
  }
}
