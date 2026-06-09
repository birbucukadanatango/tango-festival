FROM node:20-alpine AS builder

WORKDIR /app

# Bağımlılıkları yükle
COPY package*.json ./
RUN npm ci

# Kodları kopyala ve Prisma'yı generate et
COPY . .
RUN npx prisma generate

# Build al
RUN npm run build

# Production imajı
FROM node:20-alpine AS runner

WORKDIR /app
ENV NODE_ENV=production

# Gerekli dosyaları builder'dan kopyala
COPY --from=builder /app/package*.json ./
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/prisma ./prisma
COPY --from=builder /app/prisma.config.ts ./prisma.config.ts

EXPOSE 3000

# Prisma migrate deploy ve uygulamayı başlat
CMD npx prisma migrate deploy && npm start
