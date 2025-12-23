import { AsyncLocalStorage } from 'node:async_hooks';

import { Injectable } from '@nestjs/common';
import { TransactionManagerProtocol } from '@core-domain';
import { DataSource, EntityManager } from 'typeorm';

// Transaction manager using TypeORM DataSource + AsyncLocalStorage
// to provide context-aware transactions similar to TransactionContext
// in the calendar project.
@Injectable()
export class TypeOrmTransactionManager
  implements TransactionManagerProtocol
{
  private readonly storage = new AsyncLocalStorage<EntityManager | null>();

  constructor(private readonly dataSource: DataSource) {}

  hasActiveTransaction(): boolean {
    return this.storage.getStore() != null;
  }

  async withTransaction<T>(work: () => Promise<T>): Promise<T> {
    // If already in a transaction, reuse current context
    if (this.hasActiveTransaction()) {
      return work();
    }

    // Otherwise, start a new transaction and set the EntityManager in ALS
    return this.dataSource.transaction(async (em) => {
      return this.storage.run(em, () => work());
    });
  }
}
