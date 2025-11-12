-- Create database if not exists
CREATE DATABASE IF NOT EXISTS alpes_andes_dev CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Grant privileges
GRANT ALL PRIVILEGES ON alpes_andes_dev.* TO 'alpes_user'@'%';
FLUSH PRIVILEGES;
