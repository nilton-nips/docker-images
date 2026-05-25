FROM node:22-slim AS builder

RUN apt-get update && apt-get install -y git python3 make g++ && rm -rf /var/lib/apt/lists/*

ARG NEUROGLANCER_REPO=https://github.com/google/neuroglancer.git
ARG NEUROGLANCER_REF=master

RUN git clone --depth=1 --branch "$NEUROGLANCER_REF" "$NEUROGLANCER_REPO" /neuroglancer

WORKDIR /neuroglancer
RUN npm install && npm run build


FROM nginx:stable-alpine

COPY --from=builder /neuroglancer/dist/client/ /usr/share/nginx/html/

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
