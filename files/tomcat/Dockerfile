# Tomcat with the Manager app deployed and reachable remotely, protected only
# by default credentials (tomcat/tomcat, admin/admin).
FROM tomcat:9.0-jdk17-temurin

# The manager/host-manager webapps ship under webapps.dist; move them live.
RUN cp -r /usr/local/tomcat/webapps.dist/manager /usr/local/tomcat/webapps/manager \
 && cp -r /usr/local/tomcat/webapps.dist/host-manager /usr/local/tomcat/webapps/host-manager

# Default users for the manager roles.
COPY tomcat-users.xml /usr/local/tomcat/conf/tomcat-users.xml

# Remove the RemoteAddrValve so the manager UI is reachable from any host.
COPY manager-context.xml /usr/local/tomcat/webapps/manager/META-INF/context.xml
COPY manager-context.xml /usr/local/tomcat/webapps/host-manager/META-INF/context.xml

EXPOSE 8080
