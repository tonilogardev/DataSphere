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
    username VARCHAR(255) UNIQUE NOT NULL,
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
INSERT INTO Users (id, username, password_hash) VALUES 
('11111111-1111-1111-1111-111111111111', 'user_write', crypt('123', gen_salt('bf', 10))),
('22222222-2222-2222-2222-222222222222', 'user_read', crypt('321', gen_salt('bf', 10)));

-- Vincular usuarios con sus roles
INSERT INTO UserRoles (user_id, role_id) VALUES 
('11111111-1111-1111-1111-111111111111', (SELECT id FROM Roles WHERE name = 'READ_WRITE')),
('22222222-2222-2222-2222-222222222222', (SELECT id FROM Roles WHERE name = 'READ_ONLY'));

-- 2. Dominio (Activos y Riesgos)

-- Tipos de activos
CREATE TABLE Categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);

-- Peligros naturales
CREATE TABLE Hazards (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);

-- Factores o condiciones adicionales (opcional)
CREATE TABLE Conditions (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);

-- Activos
CREATE TABLE Assets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    category_id INTEGER REFERENCES Categories(id) ON DELETE RESTRICT,
    base_value DOUBLE PRECISION NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Exposición al Riesgo (Activos vs Peligros)
CREATE TABLE AssetHazardExposure (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    asset_id UUID REFERENCES Assets(id) ON DELETE CASCADE,
    hazard_id INTEGER REFERENCES Hazards(id) ON DELETE CASCADE,
    exposure_value DOUBLE PRECISION NOT NULL,
    UNIQUE(asset_id, hazard_id)
);

-- Relación Activos con Condiciones
CREATE TABLE AssetConditions (
    asset_id UUID REFERENCES Assets(id) ON DELETE CASCADE,
    condition_id INTEGER REFERENCES Conditions(id) ON DELETE CASCADE,
    PRIMARY KEY (asset_id, condition_id)
);

-- 3. Inserción de Datos de Prueba (Dummy Data)
INSERT INTO Categories (name) VALUES ('Industrial'), ('Residencial'), ('Agrícola'), ('Infraestructura Crítica');
INSERT INTO Hazards (name) VALUES ('Tornado'), ('Terremoto'), ('Inundación'), ('Huracán'), ('Incendio Forestal');
INSERT INTO Conditions (name) VALUES ('Cerca de la costa'), ('Zona Sísmica Activa'), ('Estructura Antigua'), ('Sismorresistente');

-- Insertar Activos de ejemplo
INSERT INTO Assets (id, latitude, longitude, category_id, base_value) VALUES 
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 41.3851, 2.1734, 1, 5000000), -- Fábrica en BCN
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 40.4168, -3.7038, 2, 350000),  -- Piso en MAD
('cccccccc-cccc-cccc-cccc-cccccccccccc', 39.4699, -0.3763, 3, 1200000); -- Granja en VLC

-- Insertar Exposición
INSERT INTO AssetHazardExposure (asset_id, hazard_id, exposure_value) VALUES 
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 3, 2000000), -- Fábrica vs Inundación
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 2, 50000),   -- Piso vs Terremoto
('cccccccc-cccc-cccc-cccc-cccccccccccc', 5, 800000);  -- Granja vs Incendio Forestal

-- Insertar Condiciones a los Activos
INSERT INTO AssetConditions (asset_id, condition_id) VALUES 
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 1), -- Fábrica cerca de la costa
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 3), -- Piso estructura antigua
('cccccccc-cccc-cccc-cccc-cccccccccccc', 2); -- Granja en zona sísmica activa
