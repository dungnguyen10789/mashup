// Abstraction over password hashing service.
// Implementations live in core-infra (e.g., BcryptHashService).
export interface HashServiceProtocol {
  hash(raw: string): Promise<string>;
  compare(raw: string, hash: string): Promise<boolean>;
}
