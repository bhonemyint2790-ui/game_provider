# ============================================
# Game Provider API - Multi-stage Dockerfile
# ============================================

FROM node:20-alpine AS base
WORKDIR /app

# Instalar dumb-init para gerenciamento de processos
RUN apk add --no-cache dumb-init

# Copiar arquivos de dependências
COPY package*.json ./

# Instalar TODAS as dependencias (dev + prod) para build
# Ignorar qualquer NODE_ENV que venha do ambiente externo
RUN npm ci --include=dev

# Copiar código fonte
COPY . .

# Build da aplicação NestJS
RUN npm run build

# Verificar estrutura do build
RUN ls -laR dist/ | head -50

# Criar usuário não-root para segurança
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nestjs -u 1001 && \
    chown -R nestjs:nodejs /app

# ============================================
# Development image
# ============================================
FROM base AS development
ENV NODE_ENV=development
ENV PORT=3000
EXPOSE 3000
USER nestjs
ENTRYPOINT ["dumb-init", "--"]
CMD ["npm", "run", "start:dev"]

# ============================================
# Production image
# ============================================
FROM base AS production
RUN npm prune --omit=dev
ENV NODE_ENV=production
ENV PORT=3000
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD node -e "const http=require('http'); const port=process.env.PORT || 3000; http.get('http://127.0.0.1:' + port + '/health', (r) => process.exit(r.statusCode === 200 ? 0 : 1)).on('error', () => process.exit(1));"
USER nestjs
ENTRYPOINT ["dumb-init", "--"]
CMD ["node", "dist/src/main.js"]
