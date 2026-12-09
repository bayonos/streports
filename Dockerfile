# syntax=docker/dockerfile:1

# Stage 1: Build
FROM node:20-alpine AS builder

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .

# Vite embeds these into the bundle at BUILD time.
# No Supabase variables - this app uses its own REST API only.
ARG VITE_API_URL
ENV VITE_API_URL=$VITE_API_URL

RUN npm run build


# Stage 2: Production - static files served by Nginx
FROM nginx:1.27-alpine AS production

COPY --from=builder /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

# Run as unprivileged nginx user (K8s securityContext friendly)
USER 101

CMD ["nginx", "-g", "daemon off;"]
