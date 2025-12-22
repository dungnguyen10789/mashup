import { BaseValueObject } from './base.value-object';

/**
 * Đại diện cho mật khẩu đã được hash.
 * Không bao giờ chứa plaintext password.
 */
export class PasswordHash extends BaseValueObject<string> {
  private constructor(value: string) {
    super(value);
  }

  static fromHash(hash: string): PasswordHash {
    const trimmed = hash.trim();
    if (!trimmed) {
      throw new Error('InvalidPasswordHash');
    }
    // Có thể thêm rule về độ dài / prefix (bcrypt, argon2, ...)
    return new PasswordHash(trimmed);
  }
}
