import { BaseValueObject } from './base.value-object';

export class UserId extends BaseValueObject<string> {
  private constructor(value: string) {
    super(value);
  }

  static create(value: string): UserId {
    const trimmed = value.trim();
    if (!trimmed) {
      throw new Error('InvalidUserId');
    }
    // Tùy anh sau này muốn ép UUID v4 hay không
    return new UserId(trimmed);
  }
}
