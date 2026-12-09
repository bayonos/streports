# syntax=docker/dockerfile:1

# Stage 1: Build
FROM node:20-alpine AS builder

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .

# VITE_API_URL is read from the committed .env file at build time
# and embedded into the JS bundle. No Supabase variables are needed.
RUN npm run build


# Stage 2: Production - static files served by Nginx
FROM nginx:1.27-alpine AS production

COPY --from=builder /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

# Keep the nginx image's default startup: its entrypoint needs root
# to prepare /var/cache/nginx, then nginx drops to the nginx user itself.
CMD ["nginx", "-g", "daemon off;"]
