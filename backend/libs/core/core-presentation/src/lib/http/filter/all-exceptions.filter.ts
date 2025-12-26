import {
  ArgumentsHost,
  BadRequestException,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import { HttpAdapterHost } from '@nestjs/core';
import { QueryFailedError } from 'typeorm';

// Minimal shared response shape; can be replaced with shared type from core-domain
interface BaseApiErrorDetails {
  name: string;
  code?: string | number;
  details?: unknown;
}

interface BaseApiResponse<T = unknown> {
  statusCode: number;
  message: string;
  data: T | null;
  error: BaseApiErrorDetails | null;
  timestamp: string;
  path: string;
}

@Catch()
export class AllExceptionsFilter implements ExceptionFilter {
  private readonly logger = new Logger('ExceptionsFilter');

  constructor(private readonly httpAdapterHost: HttpAdapterHost) {}

  catch(exception: unknown, host: ArgumentsHost): void {
    const { httpAdapter } = this.httpAdapterHost;
    const ctx = host.switchToHttp();

    const { status, message, error }: {
      status: number;
      message: string;
      error: BaseApiErrorDetails | null;
    } = this.mapException(exception, ctx.getRequest());

    const responseBody: BaseApiResponse<null> = {
      statusCode: status,
      message,
      data: null,
      error,
      timestamp: new Date().toISOString(),
      path: httpAdapter.getRequestUrl(ctx.getRequest()),
    };

    const logMessage = `${responseBody.error?.name ?? 'Error'}: ${responseBody.message}`;
    if (exception instanceof Error) {
      this.logger.error(logMessage, exception.stack);
    } else {
      this.logger.error(logMessage);
    }

    httpAdapter.reply(ctx.getResponse(), responseBody, status);
  }

  private mapException(
    exception: unknown,
    _request: any,
  ): { status: number; message: string; error: BaseApiErrorDetails | null } {
    // Validation error (BadRequestException from class-validator)
    if (this.isValidationError(exception)) {
      const validationException = exception as BadRequestException;
      const res = validationException.getResponse() as any;
      const errors = res?.message ?? [];
      const details = this.flattenValidationErrors(errors);

      return {
        status: HttpStatus.BAD_REQUEST,
        message: 'Validation failed',
        error: {
          name: 'ValidationError',
          details: {
            errors,
            details,
          },
        },
      };
    }

    // Standard HttpException
    if (exception instanceof HttpException) {
      const status = exception.getStatus();
      const res = exception.getResponse() as any;

      let message = 'Error occurred';
      if (typeof res === 'string') {
        message = res;
      } else if (Array.isArray(res?.message)) {
        message = res.message.join(', ');
      } else if (typeof res?.message === 'string') {
        message = res.message;
      }

      return {
        status,
        message,
        error: {
          name: exception.name,
          details: res,
        },
      };
    }

    // Database error (QueryFailedError)
    if (exception instanceof QueryFailedError) {
      const anyException = exception as any;
      const driverError = anyException.driverError ?? {};
      const errno: number | undefined = driverError.errno;
      const sqlMessage: string | undefined = driverError.sqlMessage;
      const sqlState: string | undefined = driverError.sqlState;

      const message = this.mapDatabaseErrorMessage(errno, sqlMessage);

      return {
        status: HttpStatus.BAD_REQUEST,
        message,
        error: {
          name: 'QueryFailedError',
          code: sqlState ?? errno,
          details: {
            sqlMessage,
            errno,
          },
        },
      };
    }

    // Fallback: unknown error
    const status = HttpStatus.INTERNAL_SERVER_ERROR;
    const message =
      exception instanceof Error && exception.message
        ? exception.message
        : 'Internal server error';

    return {
      status,
      message,
      error: {
        name: exception instanceof Error ? exception.name : 'Error',
      },
    };
  }

  private isValidationError(exception: unknown): boolean {
    if (!(exception instanceof BadRequestException)) {
      return false;
    }

    const res = exception.getResponse() as any;
    const messages = res?.message;
    return Array.isArray(messages);
  }

  private flattenValidationErrors(errors: any[]): string[] {
    const messages: string[] = [];

    for (const error of errors) {
      if (typeof error === 'string') {
        messages.push(error);
        continue;
      }

      const constraints = error?.constraints;
      if (constraints && typeof constraints === 'object') {
        messages.push(...Object.values(constraints as Record<string, string>));
      }
    }

    return messages;
  }

  private mapDatabaseErrorMessage(
    errno: number | undefined,
    sqlMessage: string | undefined,
  ): string {
    if (!errno) {
      return sqlMessage ?? 'Database error occurred';
    }

    switch (errno) {
      case 1062:
        return 'Duplicate entry detected. Please ensure the data is unique.';
      case 1452:
        return 'Foreign key constraint violation. Referenced record does not exist.';
      case 1406:
        return 'Data too long for the column. Please check your input.';
      case 1366:
        return 'Invalid data type. Please check your data types.';
      case 1048:
        return 'Column cannot be NULL. Please provide a value.';
      default:
        return sqlMessage?.split(' at ')[0] ?? 'Database error occurred';
    }
  }
}
