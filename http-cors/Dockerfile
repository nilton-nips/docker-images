FROM nginx:stable-alpine

COPY nginx.conf /etc/nginx/nginx.conf

# Data directory to be mounted at runtime (-v /your/data:/data)
VOLUME ["/data"]

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
