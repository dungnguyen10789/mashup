import { BaseValueObject } from './base.value-object';

export class Email extends BaseValueObject<string> {
  private constructor(value: string) {
    super(value);
  }

  static create(raw: string): Email {
    const trimmed = raw.trim();
    const lower = trimmed.toLowerCase();

    // Đơn giản: chỉ cần có '@' và một dấu chấm phía sau
    const basicEmailRegex = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;
    if (!basicEmailRegex.test(lower)) {
      throw new Error('InvalidEmail');
    }

    return new Email(lower);
  }
}
