export type HeadersMetadata = {
  requestId?: string;      // X-Request-ID
  userAgent?: string;      // User-Agent
  acceptLanguage?: string; // Accept-Language
  deviceId?: string;       // X-Device-ID
  userIdHeader?: string;   // X-User-ID (nếu có)
  ipAddress?: string;      // remote IP
};
