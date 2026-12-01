# Stage 1 - Install Dependencies 

FROM node:20-alpine AS deps 

WORKDIR /app

COPY package.json package-lock.json ./ 

RUN npm ci 

# Stage 2 - Builder 

FROM node:20-alpine AS builder

WORKDIR /app

COPY --from=deps /app/node_modules ./node_modules

COPY . .

ARG NEXT_PUBLIC_API_URL=http://18.60.44.134:5000/api

ENV NEXT_PUBLIC_API_URL=$NEXT_PUBLIC_API_URL

ENV NEXT_TELEMETRY_DISABLED=1

RUN npm run build 

#Stage 3 - Run the Application 

FROM node:20-alpine AS runner 

WORKDIR /app 

ENV NODE_ENV=production 

ENV NEXT_TELEMETRY_DISABLED=1

RUN addgroup -S nodejs && adduser -S nextjs -G nodejs

COPY package.json package-lock.json ./

RUN npm ci --omit=dev && npm cache clean --force

COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/next.config.ts ./next.config.ts

USER nextjs

EXPOSE 3000

CMD ["npm", "run", "start"]
