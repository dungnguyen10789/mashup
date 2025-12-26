export type BaseApiResponse<T> = {
  statusCode: number;
  message: string;
  data: T;
  error: unknown | null;
  timestamp: string;
  path: string;
};