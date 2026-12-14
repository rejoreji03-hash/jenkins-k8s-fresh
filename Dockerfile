
# Use lightweight Nginx image
FROM nginx:alpine

# Copy our HTML application into Nginx web directory
COPY index.html /usr/share/nginx/html/index.html

# Expose HTTP port
EXPOSE 80
