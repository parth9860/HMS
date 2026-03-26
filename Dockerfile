# Use official Tomcat 8.5 with Java 8
FROM tomcat:8.5-jdk8-openjdk

# Remove default webapps
RUN rm -rf /usr/local/tomcat/webapps/*

# Create application directory
WORKDIR /usr/local/tomcat/webapps/HMS

# Copy all project files into the Tomcat webapps directory
# We copy everything except what's in .dockerignore (if we had one)
COPY . .

# Ensure the Database driver is in the lib folder if not already there
# (Assuming it's already in WEB-INF/lib based on previous checks)

# Standard Tomcat port
EXPOSE 8080

# Start Tomcat
CMD ["catalina.sh", "run"]
