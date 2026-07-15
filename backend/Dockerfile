FROM node:20-alpine

RUN apk add --no-cache python3 make g++

WORKDIR /app

COPY package*.json ./
RUN npm ci --omit=dev

COPY src/ ./src/

EXPOSE 8000

ENV NODE_ENV=production \
    PORT=8000 \
    DB_PATH=/app/data/del.db

CMD ["node", "src/server.js"]
