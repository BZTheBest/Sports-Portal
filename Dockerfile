FROM node:22-alpine

WORKDIR /app

COPY --chown=node:node package.json package-lock.json ./

RUN npm ci --omit=dev --no-audit --no-fund

COPY --chown=node:node server.js index.html nfl-team-history.json krillion-questions.json ./
COPY --chown=node:node public/chess/tinygyal-8.pb.gz public/chess/nn-61e7af4bb97d.nnue public/chess/

USER node

EXPOSE 3000

CMD ["node", "server.js"]
