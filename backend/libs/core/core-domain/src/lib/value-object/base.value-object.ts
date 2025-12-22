export abstract class BaseValueObject<T> {
  protected constructor(public readonly value: T) {}

  equals(other: BaseValueObject<T>): boolean {
    return this.value === other.value;
  }
}
