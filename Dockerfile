
FROM node:20-alpine

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm ci

# Copy source code
COPY . .

# Build Vite frontend
RUN npm run build

# Production mode
ENV NODE_ENV=production

# Vite preview server
EXPOSE 4173

CMD ["npm", "run", "preview", "--", "--host", "0.0.0.0"]
