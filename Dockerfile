# Use the NGINX-maintained unprivileged image
FROM nginx/nginx-unprivileged@sha256:7ed6972cf804e680256d3dabe6e60e74eb47ea5ca385e9bb82e49d534cc9d6c5

# Project metadata
LABEL maintainer="CodeAlpha DevOps Project"
LABEL description="Non-root containerized Nginx Web Server"

# Copy custom Nginx configuration
COPY nginx/default.conf /etc/nginx/conf.d/default.conf

# Copy website files
COPY website/ /usr/share/nginx/html/

# Document the internal HTTP port
EXPOSE 8080

# Monitor the Nginx health endpoint
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1:8080/health || exit 1

# Keep Nginx running in the foreground
CMD ["nginx", "-g", "daemon off;"]
