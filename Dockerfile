FROM node:22-bookworm-slim
WORKDIR /app
COPY package.json ./
RUN npm install --no-audit --no-fund
COPY src ./src
COPY test ./test
RUN npx vitest run
CMD ["node","-e","console.log(1)"]
