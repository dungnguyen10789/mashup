import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { EnvConfig, EnvServiceProtocol } from '@core-domain';

@Injectable()
export class EnvService implements EnvServiceProtocol {
  constructor(private readonly configService: ConfigService) {}

  get<T extends keyof EnvConfig>(key: T): EnvConfig[T] {
    return {
      app: {
        host: this.configService.get<string>('HOST') as string,
        port: Number(this.configService.get<number>('PORT') ?? 3000),
        nodeEnv: (this.configService.get<string>('NODE_ENV') ?? 'development') as EnvConfig['app']['nodeEnv'],
        corsOrigin: this.configService.get<string>('CORS_ORIGIN') ?? '*',
        apiPrefix: this.configService.get<string>('API_PREFIX') ?? 'api',
      },
      database: {
        host: this.configService.get<string>('DB_HOST') as string,
        port: Number(this.configService.get<number>('DB_PORT') ?? 5432),
        username: this.configService.get<string>('DB_USERNAME') as string,
        password: this.configService.get<string>('DB_PASSWORD') as string,
        database: this.configService.get<string>('DB_NAME') as string,
      },
      jwt: {
        secret: this.configService.get<string>('JWT_SECRET')  as string,
        accessTokenLifetime:
          this.configService.get<string>('ACCESS_TOKEN_LIFETIME') ?? '15m',
        refreshTokenLifetime:
          this.configService.get<string>('REFRESH_TOKEN_LIFETIME') ?? '30d',
        refreshTokenSecret:
          this.configService.get<string>('JWT_REFRESH_SECRET') ??
          this.configService.get<string>('JWT_SECRET') as string,
      },
      redis: {
        host: this.configService.get<string>('REDIS_HOST') as string,
        port: Number(this.configService.get<number>('REDIS_PORT') ?? 6379),
        ttl: 60 * 60,
      },
      mail: {
        host: this.configService.get<string>('MAIL_HOST') as string,
        port: Number(this.configService.get<number>('MAIL_PORT') ?? 25),
        secure: Boolean(this.configService.get<boolean>('MAIL_SECURE') ?? false),
        requireTLS: Boolean(this.configService.get<boolean>('MAIL_REQUIRE_TLS') ?? false),
        authUser: this.configService.get<string>('MAIL_AUTH_USER') as string,
        authPass: this.configService.get<string>('MAIL_AUTH_PASS') as string,
        from: this.configService.get<string>('MAIL_FROM') as string,
        preview: Boolean(this.configService.get<boolean>('MAIL_PREVIEW') ?? false),
        templatesDir: this.configService.get<string>('MAIL_TEMPLATES_DIR') as string,
      },
      webhook: {
        slackUrl: this.configService.get<string>('WEBHOOK_SLACK_URL') as string,
        discordUrl: this.configService.get<string>('WEBHOOK_DISCORD_URL') as string,
      },
    }[key];
  }
}
