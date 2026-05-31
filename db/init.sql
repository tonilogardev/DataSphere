-- init.sql
-- Base de Datos para DataSphere

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Seguridad
CREATE TABLE Roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE Users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE UserRoles (
    user_id UUID REFERENCES Users(id) ON DELETE CASCADE,
    role_id INTEGER REFERENCES Roles(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, role_id)
);

-- Insertar roles base
INSERT INTO Roles (name) VALUES ('READ_ONLY'), ('READ_WRITE');

-- Insertar usuarios base con cifrado nativo de PostgreSQL compatible con bcrypt
INSERT INTO Users (id, email, password_hash) VALUES 
('11111111-1111-1111-1111-111111111111', 'admin@datasphere.com', crypt('admin123', gen_salt('bf', 10))),
('22222222-2222-2222-2222-222222222222', 'user@datasphere.com', crypt('user123', gen_salt('bf', 10)));

-- Vincular usuarios con sus roles
INSERT INTO UserRoles (user_id, role_id) VALUES 
('11111111-1111-1111-1111-111111111111', (SELECT id FROM Roles WHERE name = 'READ_WRITE')),
('22222222-2222-2222-2222-222222222222', (SELECT id FROM Roles WHERE name = 'READ_ONLY'));

-- 2. Dominio (Activos y Riesgos)
CREATE TABLE Categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Hazards (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Assets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    latitude DECIMAL(8, 6) NOT NULL,
    longitude DECIMAL(9, 6) NOT NULL,
    base_value DECIMAL(18, 2) NOT NULL,
    category_id INTEGER REFERENCES Categories(id) ON DELETE RESTRICT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE AssetHazardExposure (
    asset_id UUID REFERENCES Assets(id) ON DELETE CASCADE,
    hazard_id INTEGER REFERENCES Hazards(id) ON DELETE CASCADE,
    exposure_value DECIMAL(18, 2) NOT NULL,
    PRIMARY KEY (asset_id, hazard_id)
);

-- Insertar datos iniciales de dominio (opcional pero útil para testeo)
INSERT INTO Categories (name) VALUES ('Infraestructura Crítica'), ('Edificio Residencial'), ('Instalación Industrial');
INSERT INTO Hazards (name) VALUES ('Inundación'), ('Terremoto'), ('Incendio Forestal');
