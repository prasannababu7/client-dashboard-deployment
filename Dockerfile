# Multi-stage build: Node for build, Nginx for serve
FROM node:20-alpine AS builder
WORKDIR /app

# Install deps first for better cache reuse
COPY package.json package-lock.json* ./
RUN npm ci

# Copy source and build
COPY . .
RUN npm run build

# Runtime image
FROM nginx:alpine
ENV NODE_ENV=production

# Nginx config with SPA fallback
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy built assets
COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]