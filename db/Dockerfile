# Database server image: MySQL 8.2.0 initialised with the application's schema
FROM mysql:8.2.0

# Root password used by the web application (override at run time if needed)
ENV MYSQL_ROOT_PASSWORD=root

# Any .sql file in this folder is run automatically the first time the
# container starts with an empty data directory. It creates the
# `devopsterminal` database, the `theusers` table and the seed users.
COPY theusers.sql /docker-entrypoint-initdb.d/01-theusers.sql

EXPOSE 3306
