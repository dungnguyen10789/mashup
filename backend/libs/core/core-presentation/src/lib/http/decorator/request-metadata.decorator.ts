import { createParamDecorator, ExecutionContext } from '@nestjs/common';
import { HeadersMetadata } from '@core-domain';

export const RequestMetadata = createParamDecorator(
  (
    propertyKeys: keyof HeadersMetadata | Array<keyof HeadersMetadata> | undefined,
    ctx: ExecutionContext,
  ) => {
    const request = ctx.switchToHttp().getRequest();
    const metadata: HeadersMetadata = request.headersMetadata ?? {};

    if (propertyKeys !== null && propertyKeys !== undefined) {
      if (Array.isArray(propertyKeys)) {
        return propertyKeys.reduce((acc: Partial<HeadersMetadata>, key) => {
          acc[key] = metadata[key];
          return acc;
        }, {} as Partial<HeadersMetadata>);
      }

      return metadata[propertyKeys];
    }

    return metadata;
  },
);
