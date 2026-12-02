FROM node:22-alpine

WORKDIR /app

COPY --chown=node:node package.json package-lock.json ./

RUN npm ci --omit=dev --no-audit --no-fund

COPY --chown=node:node server.js index.html nfl-team-history.json krillion-questions.json ./
RUN mkdir -p public/chess && node -e 'const fs=require("node:fs/promises"); const assets=[["https://github.com/dkappe/leela-chess-weights/files/4432261/tinygyal-8.pb.gz","public/chess/tinygyal-8.pb.gz"],["https://data.stockfishchess.org/nn/nn-61e7af4bb97d.nnue","public/chess/nn-61e7af4bb97d.nnue"]]; Promise.all(assets.map(async ([url,file])=>{let failure; for(let attempt=1;attempt<=3;attempt++){try{const response=await fetch(url,{signal:AbortSignal.timeout(60000)}); if(!response.ok)throw new Error("HTTP "+response.status); const data=Buffer.from(await response.arrayBuffer()); if(data.length===0||data.length>=25*1024*1024)throw new Error("download is empty or exceeds 25 MiB"); await fs.writeFile(file,data); console.log(file+": "+data.length+" bytes"); return;}catch(error){failure=error; if(attempt<3)await new Promise(resolve=>setTimeout(resolve,2000*attempt));}} throw new Error("Could not download "+url+" after 3 attempts: "+failure.message);})).catch(error=>{console.error(error);process.exitCode=1;});'

USER node

EXPOSE 3000

CMD ["node", "server.js"]
