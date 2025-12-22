import { BaseValueObject } from './base.value-object';

/**
 * Phone VO - tối thiểu normalize về chỉ chứa số và dấu '+' đầu nếu có.
 * Không lock chặt theo 1 country để anh linh hoạt.
 */
export class Phone extends BaseValueObject<string> {
  private constructor(value: string) {
    super(value);
  }

  static create(raw: string): Phone {
    const trimmed = raw.trim();
    if (!trimmed) {
      throw new Error('InvalidPhone');
    }

    // Giữ '+' nếu ở đầu, còn lại chỉ cho phép số.
    const normalized = trimmed.replace(/[^0-9+]/g, '');

    // Không bắt buộc regex quá chặt, chỉ tránh rỗng và toàn ký tự lạ.
    if (!normalized || !/[0-9]/.test(normalized)) {
      throw new Error('InvalidPhone');
    }

    return new Phone(normalized);
  }
}
