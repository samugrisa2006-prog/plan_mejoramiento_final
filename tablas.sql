DROP DATABASE IF EXISTS parking_lot_system;
CREATE DATABASE parking_lot_system CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE parking_lot_system;



CREATE TABLE tipo_documento (
    id_tipo_documento INT AUTO_INCREMENT PRIMARY KEY,
    nombre_tipo VARCHAR(50) NOT NULL UNIQUE,
    abreviatura VARCHAR(10) NOT NULL,
    CONSTRAINT chk_nombre_tipo CHECK (nombre_tipo <> ''),
    CONSTRAINT chk_abreviatura CHECK (abreviatura <> '')
) ENGINE=InnoDB;

CREATE TABLE perfil_usuario (
    id_perfil INT AUTO_INCREMENT PRIMARY KEY,
    nombre_perfil VARCHAR(50) NOT NULL UNIQUE,
    descripcion TEXT,
    CONSTRAINT chk_nombre_perfil CHECK (nombre_perfil IN ('Administrador', 'Operador', 'Usuario'))
) ENGINE=InnoDB;

CREATE TABLE estado_usuario (
    id_estado INT AUTO_INCREMENT PRIMARY KEY,
    nombre_estado VARCHAR(20) NOT NULL UNIQUE,
    CONSTRAINT chk_estado CHECK (nombre_estado IN ('Activo', 'Inactivo'))
) ENGINE=InnoDB;

CREATE TABLE usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    codigo_usuario VARCHAR(20) NOT NULL UNIQUE,
    id_tipo_documento INT NOT NULL,
    numero_documento VARCHAR(20) NOT NULL UNIQUE,
    nombre_completo VARCHAR(200) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    celular VARCHAR(20) NOT NULL,
    fotografia VARCHAR(255),
    contrasena VARCHAR(255),
    id_perfil INT NOT NULL,
    id_estado INT NOT NULL DEFAULT 1,
    fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion DATETIME,
    CONSTRAINT fk_usuario_tipo_doc FOREIGN KEY (id_tipo_documento) REFERENCES tipo_documento(id_tipo_documento),
    CONSTRAINT fk_usuario_perfil FOREIGN KEY (id_perfil) REFERENCES perfil_usuario(id_perfil),
    CONSTRAINT fk_usuario_estado FOREIGN KEY (id_estado) REFERENCES estado_usuario(id_estado),
    CONSTRAINT chk_email CHECK (email LIKE '%@%'),
    CONSTRAINT chk_celular CHECK (celular REGEXP '^[0-9]+$')
) ENGINE=InnoDB;


CREATE TABLE marca_vehiculo (
    id_marca INT AUTO_INCREMENT PRIMARY KEY,
    nombre_marca VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;


CREATE TABLE color_vehiculo (
    id_color INT AUTO_INCREMENT PRIMARY KEY,
    nombre_color VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;


CREATE TABLE tipo_vehiculo (
    id_tipo_vehiculo INT AUTO_INCREMENT PRIMARY KEY,
    nombre_tipo VARCHAR(20) NOT NULL UNIQUE,
    CONSTRAINT chk_tipo_vehiculo CHECK (nombre_tipo IN ('Carro', 'Moto'))
) ENGINE=InnoDB;


CREATE TABLE vehiculos (
    id_vehiculo INT AUTO_INCREMENT PRIMARY KEY,
    placa VARCHAR(10) NOT NULL UNIQUE,
    id_color INT NOT NULL,
    id_marca INT NOT NULL,
    modelo VARCHAR(50) NOT NULL,
    id_tipo_vehiculo INT NOT NULL,
    id_usuario_propietario INT NOT NULL,
    fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion DATETIME,
    CONSTRAINT fk_vehiculo_color FOREIGN KEY (id_color) REFERENCES color_vehiculo(id_color),
    CONSTRAINT fk_vehiculo_marca FOREIGN KEY (id_marca) REFERENCES marca_vehiculo(id_marca),
    CONSTRAINT fk_vehiculo_tipo FOREIGN KEY (id_tipo_vehiculo) REFERENCES tipo_vehiculo(id_tipo_vehiculo),
    CONSTRAINT fk_vehiculo_propietario FOREIGN KEY (id_usuario_propietario) REFERENCES usuarios(id_usuario),
    CONSTRAINT chk_placa CHECK (placa <> '')
) ENGINE=InnoDB;


CREATE TABLE dia_semana (
    id_dia INT AUTO_INCREMENT PRIMARY KEY,
    nombre_dia VARCHAR(15) NOT NULL UNIQUE,
    numero_dia INT NOT NULL UNIQUE,
    CONSTRAINT chk_numero_dia CHECK (numero_dia BETWEEN 1 AND 7)
) ENGINE=InnoDB;


CREATE TABLE restriccion_pico_placa (
    id_restriccion INT AUTO_INCREMENT PRIMARY KEY,
    id_dia INT NOT NULL,
    ultimo_digito_placa CHAR(1) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    CONSTRAINT fk_restriccion_dia FOREIGN KEY (id_dia) REFERENCES dia_semana(id_dia),
    CONSTRAINT chk_digito CHECK (ultimo_digito_placa REGEXP '^[0-9]$'),
    CONSTRAINT uk_restriccion UNIQUE (id_dia, ultimo_digito_placa, fecha_inicio)
) ENGINE=InnoDB;


CREATE TABLE puerta_acceso (
    id_puerta INT AUTO_INCREMENT PRIMARY KEY,
    nombre_puerta VARCHAR(50) NOT NULL UNIQUE,
    ubicacion VARCHAR(100),
    activa BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;


CREATE TABLE area_parqueo (
    id_area INT AUTO_INCREMENT PRIMARY KEY,
    nombre_area VARCHAR(50) NOT NULL,
    piso_nivel VARCHAR(20) NOT NULL,
    descripcion TEXT,
    CONSTRAINT uk_area UNIQUE (nombre_area, piso_nivel)
) ENGINE=InnoDB;


CREATE TABLE estado_celda (
    id_estado_celda INT AUTO_INCREMENT PRIMARY KEY,
    nombre_estado VARCHAR(20) NOT NULL UNIQUE,
    CONSTRAINT chk_estado_celda CHECK (nombre_estado IN ('Disponible', 'Ocupado'))
) ENGINE=InnoDB;


CREATE TABLE celdas_parqueo (
    id_celda INT AUTO_INCREMENT PRIMARY KEY,
    codigo_celda VARCHAR(20) NOT NULL UNIQUE,
    id_tipo_vehiculo INT NOT NULL,
    id_area INT NOT NULL,
    id_estado_celda INT NOT NULL DEFAULT 1,
    CONSTRAINT fk_celda_tipo FOREIGN KEY (id_tipo_vehiculo) REFERENCES tipo_vehiculo(id_tipo_vehiculo),
    CONSTRAINT fk_celda_area FOREIGN KEY (id_area) REFERENCES area_parqueo(id_area),
    CONSTRAINT fk_celda_estado FOREIGN KEY (id_estado_celda) REFERENCES estado_celda(id_estado_celda)
) ENGINE=InnoDB;


CREATE TABLE tipo_movimiento (
    id_tipo_movimiento INT AUTO_INCREMENT PRIMARY KEY,
    nombre_tipo VARCHAR(20) NOT NULL UNIQUE,
    CONSTRAINT chk_tipo_mov CHECK (nombre_tipo IN ('Entrada', 'Salida'))
) ENGINE=InnoDB;


CREATE TABLE movimientos_parqueo (
    id_movimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_vehiculo INT NOT NULL,
    id_puerta INT NOT NULL,
    id_tipo_movimiento INT NOT NULL,
    id_celda INT,
    fecha_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_usuario_registro INT NOT NULL,
    observaciones TEXT,
    CONSTRAINT fk_movimiento_vehiculo FOREIGN KEY (id_vehiculo) REFERENCES vehiculos(id_vehiculo),
    CONSTRAINT fk_movimiento_puerta FOREIGN KEY (id_puerta) REFERENCES puerta_acceso(id_puerta),
    CONSTRAINT fk_movimiento_tipo FOREIGN KEY (id_tipo_movimiento) REFERENCES tipo_movimiento(id_tipo_movimiento),
    CONSTRAINT fk_movimiento_celda FOREIGN KEY (id_celda) REFERENCES celdas_parqueo(id_celda),
    CONSTRAINT fk_movimiento_usuario FOREIGN KEY (id_usuario_registro) REFERENCES usuarios(id_usuario),
    INDEX idx_fecha_hora (fecha_hora),
    INDEX idx_vehiculo_fecha (id_vehiculo, fecha_hora)
) ENGINE=InnoDB;


CREATE TABLE tipo_incidencia (
    id_tipo_incidencia INT AUTO_INCREMENT PRIMARY KEY,
    nombre_tipo VARCHAR(50) NOT NULL UNIQUE,
    CONSTRAINT chk_tipo_incidencia CHECK (nombre_tipo IN ('Rayones', 'Choques', 'Atropellamientos', 'Golpes contra muros'))
) ENGINE=InnoDB;


CREATE TABLE incidencias (
    id_incidencia INT AUTO_INCREMENT PRIMARY KEY,
    codigo_incidencia VARCHAR(20) NOT NULL UNIQUE,
    id_vehiculo INT NOT NULL,
    id_tipo_incidencia INT NOT NULL,
    fecha_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    descripcion TEXT,
    id_usuario_registro INT NOT NULL,
    CONSTRAINT fk_incidencia_vehiculo FOREIGN KEY (id_vehiculo) REFERENCES vehiculos(id_vehiculo),
    CONSTRAINT fk_incidencia_tipo FOREIGN KEY (id_tipo_incidencia) REFERENCES tipo_incidencia(id_tipo_incidencia),
    CONSTRAINT fk_incidencia_usuario FOREIGN KEY (id_usuario_registro) REFERENCES usuarios(id_usuario),
    INDEX idx_fecha_incidencia (fecha_hora)
) ENGINE=InnoDB;


CREATE TABLE notificaciones (
    id_notificacion INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario_destino INT NOT NULL,
    id_usuario_origen INT,
    asunto VARCHAR(200) NOT NULL,
    mensaje TEXT NOT NULL,
    leida BOOLEAN NOT NULL DEFAULT FALSE,
    fecha_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notif_destino FOREIGN KEY (id_usuario_destino) REFERENCES usuarios(id_usuario),
    CONSTRAINT fk_notif_origen FOREIGN KEY (id_usuario_origen) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB;


CREATE TABLE ocupacion_celdas (
    id_ocupacion INT AUTO_INCREMENT PRIMARY KEY,
    id_celda INT NOT NULL,
    id_vehiculo INT NOT NULL,
    id_movimiento_entrada INT NOT NULL,
    id_movimiento_salida INT,
    fecha_hora_entrada DATETIME NOT NULL,
    fecha_hora_salida DATETIME,
    tiempo_ocupacion_minutos INT,
    CONSTRAINT fk_ocupacion_celda FOREIGN KEY (id_celda) REFERENCES celdas_parqueo(id_celda),
    CONSTRAINT fk_ocupacion_vehiculo FOREIGN KEY (id_vehiculo) REFERENCES vehiculos(id_vehiculo),
    CONSTRAINT fk_ocupacion_entrada FOREIGN KEY (id_movimiento_entrada) REFERENCES movimientos_parqueo(id_movimiento),
    CONSTRAINT fk_ocupacion_salida FOREIGN KEY (id_movimiento_salida) REFERENCES movimientos_parqueo(id_movimiento),
    INDEX idx_celda_fecha (id_celda, fecha_hora_entrada),
    INDEX idx_vehiculo_entrada (id_vehiculo, fecha_hora_entrada)
) ENGINE=InnoDB;




INSERT INTO tipo_documento (nombre_tipo, abreviatura) VALUES
('Cédula de Ciudadanía', 'CC'),
('Cédula de Extranjería', 'CE'),
('Pasaporte', 'PA'),
('Tarjeta de Identidad', 'TI');

INSERT INTO perfil_usuario (nombre_perfil, descripcion) VALUES
('Administrador', 'Acceso total al sistema con permisos de gestión completa'),
('Operador', 'Acceso para registro de entradas, salidas y gestión operativa'),
('Usuario', 'Acceso limitado para consultar celdas y datos personales');


INSERT INTO estado_usuario (nombre_estado) VALUES
('Activo'),
('Inactivo');


INSERT INTO usuarios (codigo_usuario, id_tipo_documento, numero_documento, nombre_completo, email, celular, fotografia, contrasena, id_perfil, id_estado) VALUES
('USR001', 1, '1234567890', 'Carlos Andrés Gómez Pérez', 'carlos.gomez@email.com', '3001234567', 'foto_carlos.jpg', 'admin123', 1, 1),
('USR002', 1, '9876543210', 'María Fernanda López Castro', 'maria.lopez@email.com', '3109876543', 'foto_maria.jpg', 'oper456', 2, 1),
('USR003', 1, '1122334455', 'Juan Pablo Martínez Silva', 'juan.martinez@email.com', '3201122334', NULL, NULL, 3, 1),
('USR004', 1, '5544332211', 'Ana Sofía Rodríguez Vega', 'ana.rodriguez@email.com', '3155544332', 'foto_ana.jpg', NULL, 3, 1),
('USR005', 1, '6677889900', 'Luis Fernando Hernández Torres', 'luis.hernandez@email.com', '3206677889', NULL, NULL, 3, 1),
('USR006', 1, '9988776655', 'Laura Camila Díaz Moreno', 'laura.diaz@email.com', '3009988776', 'foto_laura.jpg', NULL, 3, 1),
('USR007', 1, '1357924680', 'Pedro Antonio Ramírez Ruiz', 'pedro.ramirez@email.com', '3101357924', NULL, 'oper789', 2, 1),
('USR008', 1, '2468013579', 'Sandra Milena García Soto', 'sandra.garcia@email.com', '3152468013', 'foto_sandra.jpg', NULL, 3, 1),
('USR009', 1, '3692581470', 'Jorge Enrique Vargas Cruz', 'jorge.vargas@email.com', '3203692581', NULL, NULL, 3, 1),
('USR010', 1, '7418529630', 'Diana Carolina Ortiz Méndez', 'diana.ortiz@email.com', '3007418529', 'foto_diana.jpg', NULL, 3, 1),
('USR011', 2, '1597534862', 'Roberto Carlos Jiménez Pardo', 'roberto.jimenez@email.com', '3101597534', NULL, NULL, 3, 1),
('USR012', 1, '9517538426', 'Claudia Patricia Suárez Pinzón', 'claudia.suarez@email.com', '3159517538', 'foto_claudia.jpg', NULL, 3, 1),
('USR013', 1, '7539518524', 'Andrés Felipe Molina Gaitán', 'andres.molina@email.com', '3207539518', NULL, NULL, 3, 1),
('USR014', 1, '1593574862', 'Mónica Alexandra Rojas Arias', 'monica.rojas@email.com', '3001593574', 'foto_monica.jpg', NULL, 3, 1),
('USR015', 1, '8527419630', 'Javier Alejandro Castro Niño', 'javier.castro@email.com', '3108527419', NULL, NULL, 3, 1),
('USR016', 1, '3216549870', 'Patricia Elena Durán Cardona', 'patricia.duran@email.com', '3153216549', 'foto_patricia.jpg', NULL, 3, 1),
('USR017', 1, '9638527410', 'Ricardo José Parra Valencia', 'ricardo.parra@email.com', '3209638527', NULL, NULL, 3, 1),
('USR018', 1, '1472583690', 'Liliana María Sandoval Luna', 'liliana.sandoval@email.com', '3001472583', 'foto_liliana.jpg', NULL, 3, 1),
('USR019', 1, '7531598246', 'Fernando Alberto Gutiérrez Roa', 'fernando.gutierrez@email.com', '3107531598', NULL, NULL, 3, 1),
('USR020', 1, '3571594680', 'Beatriz Eugenia Mora Cárdenas', 'beatriz.mora@email.com', '3153571594', 'foto_beatriz.jpg', NULL, 3, 1);


INSERT INTO marca_vehiculo (nombre_marca) VALUES
('Chevrolet'), ('Renault'), ('Mazda'), ('Toyota'), ('Honda'),
('Nissan'), ('Hyundai'), ('Kia'), ('Ford'), ('Volkswagen'),
('BMW'), ('Mercedes-Benz'), ('Suzuki'), ('Yamaha'), ('Kawasaki');


INSERT INTO color_vehiculo (nombre_color) VALUES
('Blanco'), ('Negro'), ('Gris'), ('Rojo'), ('Azul'),
('Plateado'), ('Verde'), ('Amarillo'), ('Naranja'), ('Café');


INSERT INTO tipo_vehiculo (nombre_tipo) VALUES
('Carro'),
('Moto');


INSERT INTO vehiculos (placa, id_color, id_marca, modelo, id_tipo_vehiculo, id_usuario_propietario) VALUES
('ABC123', 1, 1, 'Spark GT 2023', 1, 3),
('DEF456', 2, 2, 'Logan 2022', 1, 4),
('GHI789', 3, 3, 'CX-5 2024', 1, 5),
('JKL012', 4, 4, 'Corolla 2023', 1, 6),
('MNO345', 5, 5, 'Civic 2022', 1, 8),
('PQR678', 6, 6, 'Qashqai 2024', 1, 9),
('STU901', 1, 7, 'Tucson 2023', 1, 10),
('VWX234', 2, 8, 'Sportage 2022', 1, 11),
('YZA567', 3, 9, 'Escape 2024', 1, 12),
('BCD890', 4, 10, 'Tiguan 2023', 1, 13),
('EFG123', 5, 11, 'X3 2024', 1, 14),
('HIJ456', 6, 12, 'GLC 2023', 1, 15),
('KLM789', 7, 1, 'Onix 2022', 1, 16),
('NOP012', 8, 2, 'Sandero 2023', 1, 17),
('QRS345', 2, 13, 'Baleno 2022', 1, 18),
('TUV678', 1, 14, 'YZF-R3 2023', 2, 19),
('WXY901', 3, 15, 'Ninja 400 2024', 2, 20),
('ZAB234', 4, 13, 'Gixxer 2023', 2, 3),
('CDE567', 5, 14, 'MT-07 2022', 2, 4),
('FGH890', 6, 15, 'Z650 2024', 2, 5);


INSERT INTO dia_semana (nombre_dia, numero_dia) VALUES
('Lunes', 1),
('Martes', 2),
('Miércoles', 3),
('Jueves', 4),
('Viernes', 5),
('Sábado', 6),
('Domingo', 7);


INSERT INTO restriccion_pico_placa (id_dia, ultimo_digito_placa, activo, fecha_inicio, fecha_fin) VALUES
(1, '1', TRUE, '2024-01-01', NULL),
(1, '2', TRUE, '2024-01-01', NULL),
(2, '3', TRUE, '2024-01-01', NULL),
(2, '4', TRUE, '2024-01-01', NULL),
(3, '5', TRUE, '2024-01-01', NULL),
(3, '6', TRUE, '2024-01-01', NULL),
(4, '7', TRUE, '2024-01-01', NULL),
(4, '8', TRUE, '2024-01-01', NULL),
(5, '9', TRUE, '2024-01-01', NULL),
(5, '0', TRUE, '2024-01-01', NULL);


INSERT INTO puerta_acceso (nombre_puerta, ubicacion, activa) VALUES
('Puerta Principal Norte', 'Entrada principal, Calle 10 con Carrera 15', TRUE),
('Puerta Sur', 'Entrada secundaria, Calle 8 con Carrera 15', TRUE),
('Puerta Oriente', 'Acceso lateral, Carrera 16 con Calle 9', TRUE),
('Puerta Occidente VIP', 'Acceso especial, Carrera 14 con Calle 9', TRUE);


INSERT INTO area_parqueo (nombre_area, piso_nivel, descripcion) VALUES
('Zona A', 'Sótano 1', 'Área para carros de alta rotación'),
('Zona B', 'Sótano 1', 'Área para motos'),
('Zona C', 'Sótano 2', 'Área para carros ejecutivos'),
('Zona D', 'Sótano 2', 'Área mixta'),
('Zona E', 'Sótano 3', 'Área de almacenamiento prolongado');


INSERT INTO estado_celda (nombre_estado) VALUES
('Disponible'),
('Ocupado');


INSERT INTO celdas_parqueo (codigo_celda, id_tipo_vehiculo, id_area, id_estado_celda) VALUES
('A-01', 1, 1, 1), ('A-02', 1, 1, 1), ('A-03', 1, 1, 1), ('A-04', 1, 1, 1),
('A-05', 1, 1, 1), ('A-06', 1, 1, 1), ('A-07', 1, 1, 1), ('A-08', 1, 1, 1),
('B-01', 2, 2, 1), ('B-02', 2, 2, 1), ('B-03', 2, 2, 1), ('B-04', 2, 2, 1),
('B-05', 2, 2, 1), ('B-06', 2, 2, 1), ('B-07', 2, 2, 1), ('B-08', 2, 2, 1),
('B-09', 2, 2, 1), ('B-10', 2, 2, 1),
('C-01', 1, 3, 1), ('C-02', 1, 3, 1), ('C-03', 1, 3, 1), ('C-04', 1, 3, 1),
('C-05', 1, 3, 1), ('C-06', 1, 3, 1), ('C-07', 1, 3, 1), ('C-08', 1, 3, 1),
('D-01', 1, 4, 1), ('D-02', 1, 4, 1), ('D-03', 1, 4, 1), ('D-04', 1, 4, 1),
('D-05', 1, 4, 1), ('D-06', 1, 4, 1),
('E-01', 1, 5, 1), ('E-02', 1, 5, 1), ('E-03', 1, 5, 1), ('E-04', 1, 5, 1),
('E-05', 1, 5, 1), ('E-06', 1, 5, 1), ('E-07', 1, 5, 1), ('E-08', 1, 5, 1);


INSERT INTO tipo_movimiento (nombre_tipo) VALUES
('Entrada'),
('Salida');


INSERT INTO movimientos_parqueo (id_vehiculo, id_puerta, id_tipo_movimiento, id_celda, fecha_hora, id_usuario_registro, observaciones) VALUES
(1, 1, 1, 1, '2024-12-10 08:15:00', 2, 'Entrada normal'),
(1, 1, 2, 1, '2024-12-10 18:30:00', 2, 'Salida normal'),
(2, 1, 1, 2, '2024-12-10 08:30:00', 2, NULL),
(2, 1, 2, 2, '2024-12-10 17:45:00', 2, NULL),
(3, 2, 1, 3, '2024-12-10 09:00:00', 7, NULL),
(4, 1, 1, 4, '2024-12-10 09:15:00', 2, NULL),
(5, 3, 1, 5, '2024-12-10 09:30:00', 2, NULL),
(5, 3, 2, 5, '2024-12-10 19:00:00', 7, NULL),
(6, 1, 1, 6, '2024-12-11 08:00:00', 2, NULL),
(7, 2, 1, 7, '2024-12-11 08:20:00', 7, NULL),
(8, 1, 1, 8, '2024-12-11 08:45:00', 2, NULL),
(9, 3, 1, 27, '2024-12-11 09:10:00', 2, NULL),
(9, 3, 2, 27, '2024-12-11 18:15:00', 7, NULL),
(10, 1, 1, 28, '2024-12-11 09:30:00', 2, NULL),
(11, 2, 1, 19, '2024-12-11 10:00:00', 7, NULL),
(11, 2, 2, 19, '2024-12-11 19:30:00', 7, NULL),
(12, 1, 1, 20, '2024-12-12 08:15:00', 2, NULL),
(13, 1, 1, 21, '2024-12-12 08:30:00', 2, NULL),
(14, 2, 1, 22, '2024-12-12 09:00:00', 7, NULL),
(15, 3, 1, 23, '2024-12-12 09:20:00', 2, NULL),
(16, 1, 1, 9, '2024-12-12 10:00:00', 2, 'Moto deportiva'),
(17, 2, 1, 10, '2024-12-12 10:15:00', 7, 'Moto nueva'),
(18, 1, 1, 11, '2024-12-12 11:00:00', 2, NULL),
(19, 3, 1, 12, '2024-12-12 11:30:00', 2, NULL),
(20, 1, 1, 13, '2024-12-13 08:00:00', 2, NULL),
(1, 1, 1, 1, '2024-12-13 08:30:00', 2, 'Segunda visita'),
(2, 2, 1, 2, '2024-12-13 09:00:00', 7, NULL),
(3, 1, 1, 3, '2024-12-13 09:30:00', 2, 'Cliente frecuente'),
(4, 3, 1, 4, '2024-12-13 10:00:00', 2, NULL),
(5, 1, 1, 5, '2024-12-13 10:30:00', 2, 'Tercera visita');


INSERT INTO tipo_incidencia (nombre_tipo) VALUES
('Rayones'),
('Choques'),
('Atropellamientos'),
('Golpes contra muros');

INSERT INTO incidencias (codigo_incidencia, id_vehiculo, id_tipo_incidencia, fecha_hora, descripcion, id_usuario_registro) VALUES
('INC-001', 1, 1, '2024-12-10 12:30:00', 'Rayón en puerta del lado del conductor al salir de la celda', 2),
('INC-002', 5, 4, '2024-12-10 14:15:00', 'Golpe leve contra columna al maniobrar en reversa', 7),
('INC-003', 9, 2, '2024-12-11 11:45:00', 'Choque menor con otro vehículo al intentar parquear', 2),
('INC-004', 7, 1, '2024-12-11 16:20:00', 'Rayones en defensa trasera por contacto con muro', 7),
('INC-005', 11, 4, '2024-12-11 17:30:00', 'Golpe en espejo retrovisor contra estructura metálica', 2),
('INC-006', 14, 1, '2024-12-12 10:45:00', 'Múltiples rayones en laterales, posible vandalismo', 2),
('INC-007', 16, 1, '2024-12-12 13:00:00', 'Rayón en tanque de moto por roce con otra moto', 7),
('INC-008', 3, 2, '2024-12-13 15:30:00', 'Choque leve en estacionamiento, daño en parachoques', 2);

-- Insertar ocupaciones de celdas (histórico de uso)
INSERT INTO ocupacion_celdas (id_celda, id_vehiculo, id_movimiento_entrada, id_movimiento_salida, fecha_hora_entrada, fecha_hora_salida, tiempo_ocupacion_minutos) VALUES
(1, 1, 1, 2, '2024-12-10 08:15:00', '2024-12-10 18:30:00', 615),
(2, 2, 3, 4, '2024-12-10 08:30:00', '2024-12-10 17:45:00', 555),
(3, 3, 5, NULL, '2024-12-10 09:00:00', NULL, NULL),
(4, 4, 6, NULL, '2024-12-10 09:15:00', NULL, NULL),
(5, 5, 7, 8, '2024-12-10 09:30:00', '2024-12-10 19:00:00', 570),
(6, 6, 9, NULL, '2024-12-11 08:00:00', NULL, NULL),
(7, 7, 10, NULL, '2024-12-11 08:20:00', NULL, NULL),
(8, 8, 11, NULL, '2024-12-11 08:45:00', NULL, NULL),
(27, 9, 12, 13, '2024-12-11 09:10:00', '2024-12-11 18:15:00', 545),
(28, 10, 14, NULL, '2024-12-11 09:30:00', NULL, NULL),
(19, 11, 15, 16, '2024-12-11 10:00:00', '2024-12-11 19:30:00', 570),
(20, 12, 17, NULL, '2024-12-12 08:15:00', NULL, NULL),
(21, 13, 18, NULL, '2024-12-12 08:30:00', NULL, NULL),
(22, 14, 19, NULL, '2024-12-12 09:00:00', NULL, NULL),
(23, 15, 20, NULL, '2024-12-12 09:20:00', NULL, NULL),
(9, 16, 21, NULL, '2024-12-12 10:00:00', NULL, NULL),
(10, 17, 22, NULL, '2024-12-12 10:15:00', NULL, NULL),
(11, 18, 23, NULL, '2024-12-12 11:00:00', NULL, NULL),
(12, 19, 24, NULL, '2024-12-12 11:30:00', NULL, NULL),
(13, 20, 25, NULL, '2024-12-13 08:00:00', NULL, NULL),
(1, 1, 26, NULL, '2024-12-13 08:30:00', NULL, NULL),
(2, 2, 27, NULL, '2024-12-13 09:00:00', NULL, NULL),
(3, 3, 28, NULL, '2024-12-13 09:30:00', NULL, NULL),
(4, 4, 29, NULL, '2024-12-13 10:00:00', NULL, NULL),
(5, 5, 30, NULL, '2024-12-13 10:30:00', NULL, NULL);

INSERT INTO notificaciones (id_usuario_destino, id_usuario_origen, asunto, mensaje, leida, fecha_hora) VALUES
(1, 3, 'Actualización de datos personales', 'El usuario Juan Pablo Martínez Silva ha actualizado sus datos personales', FALSE, '2024-12-10 10:30:00'),
(1, 4, 'Actualización de datos personales', 'La usuario Ana Sofía Rodríguez Vega ha actualizado su dirección de correo', TRUE, '2024-12-11 15:45:00'),
(1, 2, 'Incidencia registrada', 'Se ha registrado una nueva incidencia INC-003 en el parqueadero', TRUE, '2024-12-11 11:50:00'),
(1, 7, 'Incidencia registrada', 'Se ha registrado la incidencia INC-006 por posible vandalismo', FALSE, '2024-12-12 10:50:00');

