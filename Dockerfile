FROM wordpress
HEALTHCHECK CMD curl --fail http://localhost:3000 || exit 1
EXPOSE 3000