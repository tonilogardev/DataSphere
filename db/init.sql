-- Base de Datos para DataSphere

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Seguridad
CREATE TABLE Roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE Users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE UserRoles (
    user_id INTEGER REFERENCES Users(id) ON DELETE CASCADE,
    role_id INTEGER REFERENCES Roles(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, role_id)
);

-- Insertar roles base
INSERT INTO Roles (name) VALUES ('READ_ONLY'), ('READ_WRITE');

-- Insertar usuarios base con cifrado nativo de PostgreSQL compatible con bcrypt
INSERT INTO Users (username, password_hash) VALUES 
('user_write', crypt('123', gen_salt('bf', 10))),
('user_read', crypt('321', gen_salt('bf', 10)));

-- Vincular usuarios con sus roles
INSERT INTO UserRoles (user_id, role_id) VALUES 
(1, (SELECT id FROM Roles WHERE name = 'READ_WRITE')),
(2, (SELECT id FROM Roles WHERE name = 'READ_ONLY'));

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

-- 4. ENTIDAD PRINCIPAL: ACTIVOS (Assets)
CREATE TABLE Assets (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    category_id INTEGER REFERENCES Categories(id) ON DELETE RESTRICT,
    base_value DOUBLE PRECISION NOT NULL, -- Valor económico base
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 5. RELACIÓN MUCHOS-A-MUCHOS: EXPOSICIÓN AL RIESGO
-- Esta tabla vincula un Activo con un Peligro, y añade el valor expuesto
CREATE TABLE AssetHazardExposure (
    id SERIAL PRIMARY KEY,
    asset_id INTEGER REFERENCES Assets(id) ON DELETE CASCADE,
    hazard_id INTEGER REFERENCES Hazards(id) ON DELETE CASCADE,
    exposure_value DOUBLE PRECISION NOT NULL, -- Dinero en riesgo por este peligro
    UNIQUE(asset_id, hazard_id)
);

-- 6. RELACIÓN MUCHOS-A-MUCHOS: CONDICIONES DEL ACTIVO
CREATE TABLE AssetConditions (
    asset_id INTEGER REFERENCES Assets(id) ON DELETE CASCADE,
    condition_id INTEGER REFERENCES Conditions(id) ON DELETE CASCADE,
    PRIMARY KEY (asset_id, condition_id)
);

-- 3. Inserción de Datos de Prueba (Dummy Data)
INSERT INTO Categories (name) VALUES ('Industrial'), ('Residencial'), ('Agrícola'), ('Infraestructura Crítica');
INSERT INTO Hazards (name) VALUES ('Tornado'), ('Terremoto'), ('Inundación'), ('Huracán'), ('Incendio Forestal');
INSERT INTO Conditions (name) VALUES ('Cerca de la costa'), ('Zona Sísmica Activa'), ('Estructura Antigua'), ('Sismorresistente');

-- Insertar Activos base (Fábrica, Piso, Granja)
INSERT INTO Assets (id, name, latitude, longitude, category_id, base_value) VALUES
(1, 'Fábrica BCN', 41.3851, 2.1734, (SELECT id FROM Categories WHERE name = 'Industrial'), 5000000.0), -- BCN
(2, 'Piso Centro MAD', 40.4168, -3.7038, (SELECT id FROM Categories WHERE name = 'Residencial'), 350000.0), -- MAD
(3, 'Granja de Naranjos VLC', 39.4699, -0.3763, (SELECT id FROM Categories WHERE name = 'Agrícola'), 1200000.0); -- VLC

-- Reset sequence for assets
SELECT setval('assets_id_seq', (SELECT MAX(id) FROM Assets));

-- Vincular Activos con Peligros (Inundación en BCN, Terremoto en MAD, Incendio en VLC)
INSERT INTO AssetHazardExposure (asset_id, hazard_id, exposure_value) VALUES
(1, (SELECT id FROM Hazards WHERE name = 'Inundación'), 2000000.0),
(2, (SELECT id FROM Hazards WHERE name = 'Terremoto'), 50000.0),
(3, (SELECT id FROM Hazards WHERE name = 'Incendio Forestal'), 800000.0);

-- Vincular Activos con sus Condiciones
INSERT INTO AssetConditions (asset_id, condition_id) VALUES
(1, (SELECT id FROM Conditions WHERE name = 'Cerca de la costa')),
(2, (SELECT id FROM Conditions WHERE name = 'Estructura Antigua')),
(3, (SELECT id FROM Conditions WHERE name = 'Zona Sísmica Activa'));
