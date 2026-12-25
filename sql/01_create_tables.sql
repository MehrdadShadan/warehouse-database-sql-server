-- Creates the warehouse database with 5 tables.
-- Safe to run again: it deletes the old WarehouseDemo database first.

USE master;
GO
IF DB_ID('WarehouseDemo') IS NOT NULL
BEGIN
    ALTER DATABASE WarehouseDemo SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE WarehouseDemo;
END;
GO
CREATE DATABASE WarehouseDemo;
GO
USE WarehouseDemo;
GO

CREATE TABLE employees (
    employee_id INT           NOT NULL PRIMARY KEY,
    full_name   NVARCHAR(100) NOT NULL,
    job_title   NVARCHAR(50)  NOT NULL
);

CREATE TABLE products (
    product_id INT           NOT NULL PRIMARY KEY,
    sku        VARCHAR(20)   NOT NULL UNIQUE,
    name       NVARCHAR(100) NOT NULL,
    category   NVARCHAR(50)  NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price > 0),
    min_stock  INT           NOT NULL CHECK (min_stock >= 0)
);

CREATE TABLE locations (
    location_id INT         NOT NULL PRIMARY KEY,
    code        VARCHAR(10) NOT NULL UNIQUE,
    zone        CHAR(1)     NOT NULL CHECK (zone IN ('A', 'B', 'C'))
);

-- One pallet holds one product and stands in one location.
-- UNIQUE on location_id means two pallets can't stand in the same place.
CREATE TABLE pallets (
    pallet_id   INT         NOT NULL PRIMARY KEY,
    label       VARCHAR(20) NOT NULL UNIQUE,
    product_id  INT         NOT NULL,
    location_id INT         NOT NULL UNIQUE,
    quantity    INT         NOT NULL CHECK (quantity >= 0),
    CONSTRAINT fk_pallets_products  FOREIGN KEY (product_id)  REFERENCES products (product_id),
    CONSTRAINT fk_pallets_locations FOREIGN KEY (location_id) REFERENCES locations (location_id)
);

-- The history of every pallet: IN = arrived, MOVE = changed place, OUT = shipped.
CREATE TABLE movements (
    movement_id   INT         NOT NULL PRIMARY KEY,
    pallet_id     INT         NOT NULL,
    employee_id   INT         NOT NULL,
    movement_type VARCHAR(4)  NOT NULL CHECK (movement_type IN ('IN', 'MOVE', 'OUT')),
    quantity      INT         NOT NULL CHECK (quantity > 0),
    moved_at      DATETIME2(0) NOT NULL,
    CONSTRAINT fk_movements_pallets   FOREIGN KEY (pallet_id)   REFERENCES pallets (pallet_id),
    CONSTRAINT fk_movements_employees FOREIGN KEY (employee_id) REFERENCES employees (employee_id)
);
GO
