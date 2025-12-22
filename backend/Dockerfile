# Build stage
FROM node:18-alpine AS builder

# Install pnpm
RUN npm install -g pnpm

WORKDIR /apps

# Copy package files
COPY package.json pnpm-lock.yaml ./

# Install dependencies
RUN pnpm install

# Copy source code
COPY . .

# Build apps
# RUN pnpm run build

# Production stage - Backend
FROM node:18-alpine AS backend

# Install pnpm in production stage
# RUN npm install -g pnpm

WORKDIR /apps

# Copy everything from builder for development
COPY --from=builder /apps ./

EXPOSE 4201
# CMD ["pnpm", "dev:be"]

# Production stage - Frontend
FROM node:18-alpine AS frontend

WORKDIR /apps

# RUN npm install -g pnpm

# COPY --from=builder /apps ./

# COPY --from=builder /apps/dist/apps/frontend /usr/share/nginx/html

# Create custom nginx config for Angular app
# RUN echo 'server { \
#     listen 4440; \
#     server_name localhost; \
#     root /usr/share/nginx/html; \
#     index index.html; \
#     location / { \
#         try_files $uri $uri/ /index.html; \
#     } \
# }' > /etc/nginx/conf.d/default.conf

EXPOSE 4440
# CMD ["nginx", "-g", "daemon off;"]
# CMD ["pnpm", "dev:fe"]