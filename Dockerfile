FROM nginx:alpine
COPY _site/ /usr/share/nginx/html
COPY docker/security-headers.conf /etc/nginx/conf.d/security-headers.conf

ENV PRODUCTION=true

# this is really just documentation
EXPOSE 80

# nginx defaults to this command
# CMD ["nginx", "-g", "daemon off;"]