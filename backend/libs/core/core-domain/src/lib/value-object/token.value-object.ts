import { BaseValueObject } from './base.value-object';

/**
 * Generic token VO - có thể dùng cho access token, refresh token, etc.
 * Nếu cần phân biệt type, anh có thể tạo AccessToken/RefreshToken extends Token sau này.
 */
export class Token extends BaseValueObject<string> {
  private constructor(value: string) {
    super(value);
  }

  static create(raw: string): Token {
    const trimmed = raw.trim();
    if (!trimmed) {
      throw new Error('InvalidToken');
    }
    return new Token(trimmed);
  }
}
