FROM ghcr.io/librespeed/speedtest:latest-alpine
RUN apk update --no-cache && apk upgrade --no-cache

## same as librespeed/speedtest 
## with no root user, use a speedtest account
# create an unprivileged user to run httpd
RUN addgroup -S -g 1000 speedtest && \
    adduser -S -D -H -u 1000 -G speedtest speedtest
# create directories
RUN mkdir -p /var/www/html /var/www/logs  /run/apache2
# change owner
RUN chown speedtest:root /var/www/logs /run/apache2

# run the librespeed/speedtest configuration bash script
# start on 8080, do not use 80  
ENV WEBPORT=8080
# do not start httpd, replace exec by echo 
RUN sed -i '/exec/s/^/echo /' /entrypoint.sh
# run configuration
RUN /entrypoint.sh

# finaly
WORKDIR /var/www/html
USER speedtest
EXPOSE ${WEBPORT}
# only start httpd
CMD ["httpd", "-DFOREGROUND"]
