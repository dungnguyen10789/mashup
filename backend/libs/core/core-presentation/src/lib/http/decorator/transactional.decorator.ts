import { Logger } from '@nestjs/common';
import { TransactionManagerProtocol } from '@core-domain';

/**
 * Marks a method to run within a TransactionManagerProtocol transaction.
 *
 * Requirements:
 * - The class must have `transactionManager: TransactionManagerProtocol` property.
 *
 * Behavior:
 * - If there is already an active transaction context, the method runs inside it.
 * - Otherwise, it starts a new transaction via `withTransaction`.
 */
export function Transactional() {
  const logger = new Logger('Transactional');

  return function (
    target: object,
    propertyKey: string,
    descriptor: PropertyDescriptor,
  ) {
    const originalMethod = descriptor.value;
    const className = target.constructor.name;

    descriptor.value = async function (...args: object[]) {
      const self = this as { transactionManager?: TransactionManagerProtocol };

      if (!self.transactionManager) {
        throw new Error(
          `${className} must have 'transactionManager: TransactionManagerProtocol' to use @Transactional().`,
        );
      }

      const tx = self.transactionManager;

      if (tx.hasActiveTransaction()) {
        logger.debug(`Reusing existing transaction in ${className}.${propertyKey}`);
        return originalMethod.apply(this, args);
      }

      logger.debug(`Starting new transaction in ${className}.${propertyKey}`);
      return tx.withTransaction(async () => {
        try {
          return await originalMethod.apply(this, args);
        } catch (error: unknown) {
          logger.error(
            `Transaction failed in ${className}.${propertyKey}: ${error instanceof Error ? error.message : 'Unknown error'}`,
            error instanceof Error ? error.stack : undefined,
          );
          throw error;
        }
      });
    };

    return descriptor;
  };
}
