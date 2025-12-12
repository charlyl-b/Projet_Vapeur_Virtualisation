FROM node:22-alpine AS builder

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production && npm cache clean --force

COPY prisma/schema.prisma ./prisma/
RUN npx prisma generate

FROM node:22-alpine

RUN apk add --no-cache openssl

WORKDIR /app

COPY --from=builder /app/node_modules ./node_modules
COPY server.js ./
COPY prisma ./prisma
COPY public ./public
COPY views ./views

EXPOSE 8000

CMD ["sh", "-c", "npx prisma migrate deploy && node server.js"]
