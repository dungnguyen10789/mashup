export abstract class BaseEntity<EntityId = string> {
  constructor(
    public readonly id: EntityId,
    public readonly createdAt: Date,
    public readonly updatedAt: Date,
  ) {}

  equals(other: BaseEntity<EntityId>): boolean {
    return this.id === other.id;
  }
}