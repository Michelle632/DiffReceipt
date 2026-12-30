FROM node:22-alpine
# The mounted project belongs to the host user, so Git needs to be told it is safe to read.
RUN apk add --no-cache git && git config --system --add safe.directory '*'
WORKDIR /opt/diffreceipt
COPY package.json LICENSE ./
COPY bin bin
COPY lib lib
WORKDIR /work
ENTRYPOINT ["node", "/opt/diffreceipt/bin/diffreceipt.js"]
CMD ["--format", "markdown"]
