-- NOTE: Replace the passwords below with your own before running
-- Never commit real passwords to GitHub

CREATE DATABASE IF NOT EXISTS seamlessdb;

CREATE USER 'db_admin'@'localhost' IDENTIFIED BY 'your-password-here';
GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, DROP, REFERENCES
  ON seamlessdb.* TO 'db_admin'@'localhost';

CREATE USER 'db_backup'@'localhost' IDENTIFIED BY 'your-password-here';
GRANT SELECT, LOCK TABLES, SHOW VIEW, EVENT, TRIGGER
  ON seamlessdb.* TO 'db_backup'@'localhost';

GRANT PROCESS ON *.* TO 'db_backup'@'localhost';

FLUSH PRIVILEGES;
