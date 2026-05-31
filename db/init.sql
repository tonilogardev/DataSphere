-- init.sql
-- Base de Datos para DataSphere

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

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
INSERT INTO Roles (name) VALUES ('Admin'), ('RiskAnalyst'), ('User');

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
