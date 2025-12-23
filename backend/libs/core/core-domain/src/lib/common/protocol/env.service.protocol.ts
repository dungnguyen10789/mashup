export interface EnvDatabase {
  host: string;
  port: number;
  username: string;
  password: string;
  database: string;
}

export interface EnvJwt {
  secret: string;
  accessTokenLifetime: string; // e.g. '15m'
  refreshTokenLifetime: string; // e.g. '30d'
  refreshTokenSecret: string;
}

export interface EnvApp {
  host: string;
  port: number;
  nodeEnv: 'development' | 'production' | 'test';
  corsOrigin: string;
  apiPrefix: string;
}

export interface EnvRedis {
  host: string;
  port: number;
  ttl: number;
}

export interface EnvMail {
  host: string;
  port: number;
  secure: boolean;
  requireTLS: boolean;
  authUser: string;
  authPass: string;
  from: string;
  preview: boolean;
  templatesDir: string;
}

export interface EnvWebhook {
  slackUrl: string;
  discordUrl: string;
}

export interface EnvConfig {
  app: EnvApp;
  database: EnvDatabase;
  jwt: EnvJwt;
  redis: EnvRedis;
  mail: EnvMail;
  webhook: EnvWebhook;
}

export interface EnvServiceProtocol {
  get<T extends keyof EnvConfig>(key: T): EnvConfig[T] 
}
