FROM tomcat:10.1-jdk21

RUN rm -rf /usr/local/tomcat/webapps/*

WORKDIR /build
COPY src/main/java ./java
COPY src/main/webapp /usr/local/tomcat/webapps/ROOT

RUN mkdir -p /usr/local/tomcat/webapps/ROOT/WEB-INF/classes \
    && find ./java -name "*.java" > sources.txt \
    && javac -d /usr/local/tomcat/webapps/ROOT/WEB-INF/classes \
       -cp "/usr/local/tomcat/lib/servlet-api.jar:/usr/local/tomcat/webapps/ROOT/WEB-INF/lib/*" \
       @sources.txt \
    && rm -rf /build

WORKDIR /usr/local/tomcat
EXPOSE 8080

CMD ["sh", "-c", "sed -i \"s/port=\\\"8080\\\"/port=\\\"${PORT:-8080}\\\"/\" /usr/local/tomcat/conf/server.xml && exec catalina.sh run"]
