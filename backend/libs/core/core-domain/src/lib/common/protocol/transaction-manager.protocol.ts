// Generic transaction manager abstraction with context awareness.
// Implementations may use AsyncLocalStorage or similar to track active transactions.
export interface TransactionManagerProtocol {
  withTransaction<T>(work: () => Promise<T>): Promise<T>;

  // Whether there is an active transaction context for the current async flow.
  hasActiveTransaction(): boolean;
}
