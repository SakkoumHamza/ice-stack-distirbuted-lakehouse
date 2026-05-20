-- Create schemas for Medallion Architecture
CREATE SCHEMA IF NOT EXISTS iceberg.default_bronze;
CREATE SCHEMA IF NOT EXISTS iceberg.default_silver;
CREATE SCHEMA IF NOT EXISTS iceberg.default_gold;