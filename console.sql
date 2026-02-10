
DROP DATABASE IF EXISTS kenpo_escuela;

CREATE DATABASE kenpo_escuela
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
USE kenpo_escuela;
SET sql_safe_updates = 0;

CREATE TABLE kenpo_escuelas (
                                id_kenpo_escuela INT AUTO_INCREMENT PRIMARY KEY,
                                nombre_dojo VARCHAR(50) NOT NULL,
                                direccion VARCHAR(150),
                                contacto VARCHAR(100),
                                correo VARCHAR(100),
                                rut_comercial VARCHAR(20)
);

CREATE TABLE grados (
                        id_grado INT AUTO_INCREMENT PRIMARY KEY,
                        nombre VARCHAR(50),
                        color VARCHAR(30),
                        orden INT NOT NULL,
                        horas INT
);

CREATE TABLE existencias (
                             codigo_inventario INT AUTO_INCREMENT PRIMARY KEY,
                             cant_mobiliario INT,
                             cant_tatamis INT,
                             cant_uniformes INT,
                             cant_cinturones INT,
                             cant_implementos_pelea INT,
                             cant_implementos_seguridad INT,
                             id_escuela INT not null,
                             FOREIGN KEY (id_escuela) REFERENCES kenpo_escuelas(id_kenpo_escuela)

);

CREATE TABLE tecnicas_defensa (
                                  id_tecnica INT AUTO_INCREMENT PRIMARY KEY,
                                  nombre VARCHAR(100),
                                  descripcion TEXT,
                                  id_grado INT,
                                  FOREIGN KEY (id_grado) REFERENCES grados(id_grado)
);

CREATE TABLE set_formas (
                            id_set_forma INT AUTO_INCREMENT PRIMARY KEY,
                            nombre VARCHAR(100),
                            descripcion TEXT,
                            id_grado INT,
                            FOREIGN KEY (id_grado) REFERENCES grados(id_grado)
);

CREATE TABLE personas (
                          id_persona INT AUTO_INCREMENT PRIMARY KEY,
                          rut VARCHAR(15) UNIQUE NOT NULL,
                          nombres VARCHAR(100),
                          apellido_1 VARCHAR(50),
                          apellido_2 VARCHAR(50),
                          genero VARCHAR(20),
                          fecha_nacimiento DATE,
                          telefono VARCHAR(20),
                          correo VARCHAR(100),
                          id_grado INT,
                          id_escuela int not null,
                          FOREIGN KEY (id_grado) REFERENCES grados(id_grado),
                          FOREIGN KEY (id_escuela) REFERENCES kenpo_escuelas(id_kenpo_escuela)
);


CREATE TABLE alumnos (
                         id_alumno INT AUTO_INCREMENT PRIMARY KEY,
                         id_persona INT NOT NULL,
                         FOREIGN KEY (id_persona) REFERENCES personas(id_persona)
);

CREATE TABLE instructores (
                            id_instructor INT AUTO_INCREMENT PRIMARY KEY,
                            fecha_certificacion DATE NOT NULL,
                            estado BOOLEAN,
                            id_persona INT NOT NULL,
                            FOREIGN KEY (id_persona) REFERENCES personas(id_persona)
);

CREATE TABLE tipos_clases (
                              id_tipo_clase INT AUTO_INCREMENT PRIMARY KEY,
                              tipo VARCHAR(50),
                              descripcion TEXT
);

CREATE TABLE estado_clases (
                               id_estado_clase INT AUTO_INCREMENT PRIMARY KEY,
                               estado VARCHAR(50),
                               descripcion TEXT
);

CREATE TABLE clases (
                        id_clase INT AUTO_INCREMENT PRIMARY KEY,
                        id_tipoclase INT,
                        enfoque_tecnico VARCHAR(200) Not NULL ,
                        id_estado_clase INT,
                        FOREIGN KEY (id_tipoclase) REFERENCES tipos_clases(id_tipo_clase),
                        FOREIGN KEY (id_estado_clase) REFERENCES estado_clases(id_estado_clase)
);


CREATE TABLE asistencias (
                             id_asistencia INT AUTO_INCREMENT PRIMARY KEY,
                             hora_inicio TIME NOT NULL,
                             hora_fin TIME NOT NULL,
                             fecha DATE NOT NULL,
                             id_clase INT NOT NULL,
                             id_alumno INT NOT NULL,
                             id_instructor INT NOT NULL,
                             FOREIGN KEY (id_clase) REFERENCES clases(id_clase),
                             FOREIGN KEY (id_alumno) REFERENCES alumnos(id_alumno),
                             FOREIGN KEY (id_instructor) REFERENCES instructores(id_instructor)
);

CREATE TABLE examenes (
                          id_examen INT AUTO_INCREMENT PRIMARY KEY,
                          fecha DATE,
                          aprobado BOOLEAN,
                          valor DECIMAL(10,2),
                          realizado BOOLEAN,
                          grado_postulado INT,
                          id_alumno INT NOT NULL,
                          id_instructor INT NOT NULL,

                          FOREIGN KEY (id_alumno) REFERENCES alumnos(id_alumno),
                          FOREIGN KEY (id_instructor) REFERENCES instructores(id_instructor),
                          FOREIGN KEY (grado_postulado) REFERENCES grados(id_grado)
);

CREATE TABLE matriculas (
                            id_matricula INT AUTO_INCREMENT PRIMARY KEY,
                            monto DECIMAL(10,2),
                            fecha DATE NOT NULL,
                            vigencia DATE,
                            arancel DECIMAL(10,2),
                            num_cuotas INT,
                            id_alumno INT,
                            estado VARCHAR(20) NOT NULL,
                            FOREIGN KEY (id_alumno) REFERENCES alumnos(id_alumno)
);

CREATE TABLE mensualidades (
                               id_mensualidad INT AUTO_INCREMENT PRIMARY KEY,
                               cuota_n INT NOT NULL,
                               monto DECIMAL(10,2) NOT NULL,
                               fecha DATE NOT NULL,
                               id_matricula INT NOT NULL,
                               FOREIGN KEY (id_matricula) REFERENCES matriculas(id_matricula)
);

CREATE TABLE pagos_extras (
                              id_pago_extra INT NOT NULL AUTO_INCREMENT PRIMARY KEY UNIQUE,
                              cinturon BOOLEAN,
                              id_examen INT NOT NULL,
                              id_matricula INT NOT NULL,
                              FOREIGN KEY (id_examen) REFERENCES examenes(id_examen),
                              FOREIGN KEY (id_matricula) REFERENCES matriculas(id_matricula)
);

CREATE TABLE detalles_pago (
                               id_pago INT NOT NULL AUTO_INCREMENT PRIMARY KEY UNIQUE,
                               monto DECIMAL(10,2) NOT NULL,
                               fecha DATE NOT NULL,
                               medio_pago VARCHAR(50),
                               id_mensualidad INT,
                               id_pago_extra INT,
                               FOREIGN KEY (id_mensualidad) REFERENCES mensualidades(id_mensualidad),
                               FOREIGN KEY (id_pago_extra) REFERENCES pagos_extras(id_pago_extra)
);


/* ============================================================
   SEED / POBLADO DE DATOS PARA: kenpo_escuela (MySQL 9.5)

   Requisitos del ejercicio:
   - Trabajar SOLO con 3 escuelas
   - Poblar con al menos 15 registros por tabla (donde sea posible con el modelo)
   - Diferenciar ALUMNOS e INSTRUCTORES
   - Generar PAGOS de matrículas y PAGOS extras
   - Generar ASISTENCIAS
   - Para técnicas_defensa y set_formas: generar entre 3 y 5 por grado
   - Script comentado, mostrando el propósito de cada bloque

   Notas importantes sobre el MODELO (para integridad/coherencia):
   - alumnos e instructor son “roles” de una persona. Este modelo permite que
     una persona sea alumno, instructor, o ambos (pero aquí los diferenciamos).
   - detalles_pago permite NULL en id_mensualidad y NULL en id_pago_extra,
     así que podemos registrar pagos “solo mensualidad” o “solo extra” o ambos.

   Recomendación didáctica:
   - Ejecuta este script DESPUÉS del DDL.
   ============================================================ */

USE kenpo_escuela;

SET sql_safe_updates = 0;

/* Limpieza (opcional si estás repoblando sobre una BD existente):
   - OJO: si ya usaste DROP DATABASE + CREATE DATABASE del DDL, NO es necesario.
   - Aquí no se hace TRUNCATE para no pelear con el orden de las FKs.
*/

/* ============================================================
   1) ESCUELAS (3 escuelas)
   - Base para existencias y para asignar personas a escuelas
   ============================================================ */
INSERT INTO kenpo_escuelas (nombre_dojo, direccion, contacto, correo, rut_comercial) VALUES
                                                                                         ('Dojo Kenpo Centro',   'Av. Principal 123, Centro',  'Recepción Centro',  'centro@dojo.cl',   '76.111.111-1'),
                                                                                         ('Dojo Kenpo Norte',    'Av. Norte 456, Norte',       'Recepción Norte',   'norte@dojo.cl',    '76.222.222-2'),
                                                                                         ('Dojo Kenpo Sur',      'Av. Sur 789, Sur',           'Recepción Sur',     'sur@dojo.cl',      '76.333.333-3');

/* ============================================================
   2) GRADOS (15 grados)
   - Sirven como FK para personas.id_grados
   - y también como FK para examenes.grado_postulado
   ============================================================ */
INSERT INTO grados (nombre, color, orden, horas) VALUES
                                                     ('Blanco',       'Blanco',  1,  20),
                                                     ('Amarillo',     'Amarillo',2,  30),
                                                     ('Naranja',      'Naranja', 3,  40),
                                                     ('Morado',       'Morado',  4,  50),
                                                     ('Azul',         'Azul',    5,  60),
                                                     ('Verde',        'Verde',   6,  70),
                                                     ('Café',         'Café',    7,  80),
                                                     ('Rojo',         'Rojo',    8,  90),
                                                     ('Rojo 2',       'Rojo',    9,  100),
                                                     ('Negro 1° Dan', 'Negro',   10, 120),
                                                     ('Negro 2° Dan', 'Negro',   11, 140),
                                                     ('Negro 3° Dan', 'Negro',   12, 160),
                                                     ('Negro 4° Dan', 'Negro',   13, 180),
                                                     ('Negro 5° Dan', 'Negro',   14, 200),
                                                     ('Negro 6° Dan', 'Negro',   15, 220);

/* ============================================================
   3) EXISTENCIAS (3 registros: 1 por escuela)
   - id_escuela es UNIQUE NOT NULL -> 1 inventario por escuela
   ============================================================ */
INSERT INTO existencias
(cant_mobiliario, cant_tatamis, cant_uniformes, cant_cinturones, cant_implementos_pelea, cant_implementos_seguridad, id_escuela) VALUES
                                                                                                      (12, 40, 35, 60, 15, 25, 1), -- Centro
                                                                                                      (10, 30, 28, 50, 12, 20, 2), -- Norte
                                                                                                      (14, 45, 40, 70, 18, 30, 3); -- Sur

/* ============================================================
   4) TÉCNICAS DEFENSA (entre 3 y 5 por grado)
   - Para asegurar “3..5 por grado”, se generan 3 por cada grado (15*3 = 45)
   - Total: 45 registros
   ============================================================ */
INSERT INTO tecnicas_defensa (nombre, descripcion, id_grado) VALUES
-- Grado 1
('Técnica 1.1 - Bloqueo básico', 'Bloqueo simple y contraataque directo.', 1),
('Técnica 1.2 - Desvío exterior', 'Desvío exterior con control de línea.', 1),
('Técnica 1.3 - Salida lateral',  'Paso lateral y respuesta con golpe corto.', 1),
-- Grado 2
('Técnica 2.1 - Cobertura alta',  'Cobertura y contraataque a zona media.', 2),
('Técnica 2.2 - Control muñeca',  'Control de muñeca y liberación.', 2),
('Técnica 2.3 - Chequeo básico',  'Chequeo de distancia, base y equilibrio.', 2),
-- Grado 3
('Técnica 3.1 - Entrada diagonal', 'Entrada diagonal con golpe y control.', 3),
('Técnica 3.2 - Bloqueo + codo',   'Bloqueo y remate con codo corto.', 3),
('Técnica 3.3 - Barrido simple',   'Barrido simple con control del centro.', 3),
-- Grado 4
('Técnica 4.1 - Defensa patada baja', 'Chequeo de patada baja y respuesta.', 4),
('Técnica 4.2 - Giro controlado',     'Giro con control de guardia.', 4),
('Técnica 4.3 - Salida por ángulo',   'Salida por ángulo y control de brazo.', 4),
-- Grado 5
('Técnica 5.1 - Control de brazo', 'Control del brazo con desplazamiento.', 5),
('Técnica 5.2 - Puño martillo',    'Uso de puño martillo en corta distancia.', 5),
('Técnica 5.3 - Rodilla al centro', 'Entrada con rodilla y control.', 5),
-- Grado 6
('Técnica 6.1 - Codo descendente', 'Codo descendente y control de cabeza.', 6),
('Técnica 6.2 - Cambio de nivel',  'Cambio de nivel y defensa de agarre.', 6),
('Técnica 6.3 - Proyección simple', 'Proyección simple con palanca.', 6),
-- Grado 7
('Técnica 7.1 - Control doble', 'Control doble de brazos y salida.', 7),
('Técnica 7.2 - Barrido avanzado', 'Barrido con mejor timing y distancia.', 7),
('Técnica 7.3 - Desarme básico', 'Principios de desarme (sin arma real).', 7),
-- Grado 8
('Técnica 8.1 - Defensa línea media', 'Defensa en línea media con ángulo.', 8),
('Técnica 8.2 - Codo + rodilla',      'Combinación de codo y rodilla.', 8),
('Técnica 8.3 - Control a suelo',     'Control y transición a suelo.', 8),
-- Grado 9
('Técnica 9.1 - Proyección por cadera', 'Proyección por cadera (básica).', 9),
('Técnica 9.2 - Palanca de brazo',      'Palanca de brazo y control.', 9),
('Técnica 9.3 - Defensa agarre fuerte', 'Salida ante agarre fuerte.', 9),
-- Grado 10
('Técnica 10.1 - Timing avanzado',  'Trabajo de timing ante ataque continuo.', 10),
('Técnica 10.2 - Ángulos maestros', 'Uso de ángulos para minimizar daño.', 10),
('Técnica 10.3 - Control continuo', 'Control continuo sin perder base.', 10),
-- Grado 11
('Técnica 11.1 - Defensa múltiple', 'Principios de movilidad y cobertura.', 11),
('Técnica 11.2 - Secuencia fluida', 'Encadenamiento sin pausas.', 11),
('Técnica 11.3 - Remates cortos',   'Remates cortos en distancia cerrada.', 11),
-- Grado 12
('Técnica 12.1 - Control avanzado', 'Control avanzado y salida segura.', 12),
('Técnica 12.2 - Barrido y control', 'Barrido y control posterior.', 12),
('Técnica 12.3 - Dominio de centro', 'Dominio del centro y presión.', 12),
-- Grado 13
('Técnica 13.1 - Lectura de intención', 'Lectura previa y anticipación.', 13),
('Técnica 13.2 - Ajuste en tiempo real', 'Ajuste ante cambios de ataque.', 13),
('Técnica 13.3 - Control de distancia',  'Control fino de distancia.', 13),
-- Grado 14
('Técnica 14.1 - Flujo maestro', 'Flujo maestro y adaptación.', 14),
('Técnica 14.2 - Control total', 'Control total con mínima fuerza.', 14),
('Técnica 14.3 - Transiciones',  'Transiciones limpias entre fases.', 14),
-- Grado 15
('Técnica 15.1 - Estrategia',   'Estrategia y toma de decisiones.', 15),
('Técnica 15.2 - Eficiencia',   'Eficiencia de movimiento y energía.', 15),
('Técnica 15.3 - Maestría',     'Maestría y refinamiento técnico.', 15);

/* ============================================================
   5) SETS / FORMAS (entre 3 y 5 por grado)
   - Se generan 3 por grado (15*3 = 45)
   ============================================================ */
INSERT INTO set_formas (nombre, descripcion, id_grado) VALUES
-- Grado 1
('Forma 1.1', 'Forma base de coordinación.', 1),
('Forma 1.2', 'Forma base con desplazamiento.', 1),
('Set 1.3',   'Set básico de manos.', 1),
-- Grado 2
('Forma 2.1', 'Forma con giros simples.', 2),
('Forma 2.2', 'Forma con cambios de guardia.', 2),
('Set 2.3',   'Set de manos intermedio.', 2),
-- Grado 3
('Forma 3.1', 'Forma con desplazamientos diagonales.', 3),
('Forma 3.2', 'Forma con control de ritmo.', 3),
('Set 3.3',   'Set de piernas básico.', 3),
-- Grado 4
('Forma 4.1', 'Forma de fluidez inicial.', 4),
('Forma 4.2', 'Forma con cambios de nivel.', 4),
('Set 4.3',   'Set mixto inicial.', 4),
-- Grado 5
('Forma 5.1', 'Forma de precisión.', 5),
('Forma 5.2', 'Forma de control de centro.', 5),
('Set 5.3',   'Set de coordinación media.', 5),
-- Grado 6
('Forma 6.1', 'Forma avanzada de ritmo.', 6),
('Forma 6.2', 'Forma de transición.', 6),
('Set 6.3',   'Set de piernas intermedio.', 6),
-- Grado 7
('Forma 7.1', 'Forma de combinaciones.', 7),
('Forma 7.2', 'Forma con mayor velocidad.', 7),
('Set 7.3',   'Set avanzado de manos.', 7),
-- Grado 8
('Forma 8.1', 'Forma avanzada de control.', 8),
('Forma 8.2', 'Forma de adaptación.', 8),
('Set 8.3',   'Set de combate técnico.', 8),
-- Grado 9
('Forma 9.1', 'Forma de dominio de distancia.', 9),
('Forma 9.2', 'Forma de presión y salida.', 9),
('Set 9.3',   'Set de transición avanzada.', 9),
-- Grado 10
('Forma 10.1', 'Forma Dan 1 - base', 10),
('Forma 10.2', 'Forma Dan 1 - fluidez', 10),
('Set 10.3',   'Set Dan 1 - conceptos', 10),
-- Grado 11
('Forma 11.1', 'Forma Dan 2 - base', 11),
('Forma 11.2', 'Forma Dan 2 - precisión', 11),
('Set 11.3',   'Set Dan 2 - conceptos', 11),
-- Grado 12
('Forma 12.1', 'Forma Dan 3 - base', 12),
('Forma 12.2', 'Forma Dan 3 - adaptación', 12),
('Set 12.3',   'Set Dan 3 - conceptos', 12),
-- Grado 13
('Forma 13.1', 'Forma Dan 4 - base', 13),
('Forma 13.2', 'Forma Dan 4 - timing', 13),
('Set 13.3',   'Set Dan 4 - conceptos', 13),
-- Grado 14
('Forma 14.1', 'Forma Dan 5 - base', 14),
('Forma 14.2', 'Forma Dan 5 - maestría', 14),
('Set 14.3',   'Set Dan 5 - conceptos', 14),
-- Grado 15
('Forma 15.1', 'Forma Dan 6 - base', 15),
('Forma 15.2', 'Forma Dan 6 - refinamiento', 15),
('Set 15.3',   'Set Dan 6 - conceptos', 15);

/* ============================================================
   6) PERSONAS (mínimo 15)
   - Aquí generamos 30 personas:
     * 24 serán alumnos (solo alumnos)
     * 6 serán instructores (solo instructores)
   - Repartidas entre 3 escuelas
   - id_grados: variado
   ============================================================ */
INSERT INTO personas
(rut, nombres, apellido_1, apellido_2, genero, fecha_nacimiento, telefono, correo, id_grado, id_escuela)
VALUES
-- Instructores (6)
('11.111.111-1','Ricardo','Fuentes','Lagos','Masculino','1985-02-10','+56950000001','ricardo.fuentes@dojo.cl',12,1),
('11.111.111-2','Valentina','Rojas','Mella','Femenino','1988-06-22','+56950000002','valentina.rojas@dojo.cl',13,1),
('11.111.111-3','Sergio','Navarro','Díaz','Masculino','1983-09-15','+56950000003','sergio.navarro@dojo.cl',14,2),
('11.111.111-4','Camila','Muñoz','Reyes','Femenino','1990-01-08','+56950000004','camila.munoz@dojo.cl',11,2),
('11.111.111-5','Pablo','Vargas','Silva','Masculino','1987-12-01','+56950000005','pablo.vargas@dojo.cl',10,3),
('11.111.111-6','Daniela','Herrera','Torres','Femenino','1989-03-19','+56950000006','daniela.herrera@dojo.cl',12,3),

-- Alumnos (24)
('22.000.001-1','Ana','Pérez','Gómez','Femenino','2006-05-11','+56960000001','ana.perez@alumno.cl',2,1),
('22.000.002-2','Bruno','Soto','López','Masculino','2005-11-03','+56960000002','bruno.soto@alumno.cl',1,1),
('22.000.003-3','Carla','Rojas','Díaz','Femenino','2004-07-21','+56960000003','carla.rojas@alumno.cl',3,1),
('22.000.004-4','Diego','Muñoz','Silva','Masculino','2007-02-14','+56960000004','diego.munoz@alumno.cl',2,1),
('22.000.005-5','Elena','Vega','Torres','Femenino','2003-09-30','+56960000005','elena.vega@alumno.cl',4,1),
('22.000.006-6','Felipe','Castro','Araya','Masculino','2002-04-09','+56960000006','felipe.castro@alumno.cl',5,1),
('22.000.007-7','Gina','Flores','Mella','Femenino','2006-12-12','+56960000007','gina.flores@alumno.cl',1,1),
('22.000.008-8','Hugo','Campos','Leiva','Masculino','2005-08-18','+56960000008','hugo.campos@alumno.cl',2,1),

('22.000.009-9','Inés','Morales','Vega','Femenino','2004-03-25','+56960000009','ines.morales@alumno.cl',3,2),
('22.000.010-0','Javier','Gutiérrez','Ríos','Masculino','2003-10-10','+56960000010','javier.gutierrez@alumno.cl',4,2),
('22.000.011-1','Karla','Sepúlveda','Pinto','Femenino','2007-06-06','+56960000011','karla.sepulveda@alumno.cl',1,2),
('22.000.012-2','Luis','Valenzuela','Fuentes','Masculino','2002-01-27','+56960000012','luis.valenzuela@alumno.cl',5,2),
('22.000.013-3','María','Contreras','Salinas','Femenino','2006-09-02','+56960000013','maria.contreras@alumno.cl',2,2),
('22.000.014-4','Nicolás','Tapia','Lagos','Masculino','2004-12-29','+56960000014','nicolas.tapia@alumno.cl',3,2),
('22.000.015-5','Olivia','Paredes','Reyes','Femenino','2005-02-08','+56960000015','olivia.paredes@alumno.cl',4,2),
('22.000.016-6','Tomás','Figueroa','Díaz','Masculino','2003-07-07','+56960000016','tomas.figueroa@alumno.cl',6,2),

('22.000.017-7','Valeria','Sanhueza','Silva','Femenino','2006-01-16','+56960000017','valeria.sanhueza@alumno.cl',2,3),
('22.000.018-8','Matías','Aravena','Torres','Masculino','2005-04-04','+56960000018','matias.aravena@alumno.cl',1,3),
('22.000.019-9','Fernanda','Lara','Mella','Femenino','2004-08-22','+56960000019','fernanda.lara@alumno.cl',3,3),
('22.000.020-0','Cristóbal','Riquelme','Vega','Masculino','2007-11-11','+56960000020','cristobal.riquelme@alumno.cl',2,3),
('22.000.021-1','Isidora','Saavedra','Ríos','Femenino','2003-03-13','+56960000021','isidora.saavedra@alumno.cl',5,3),
('22.000.022-2','Benjamín','Mora','Pinto','Masculino','2002-09-09','+56960000022','benjamin.mora@alumno.cl',4,3),
('22.000.023-3','Martina','Pino','Fuentes','Femenino','2006-10-05','+56960000023','martina.pino@alumno.cl',1,3),
('22.000.024-4','Gabriel','Soto','Salinas','Masculino','2005-05-20','+56960000024','gabriel.soto@alumno.cl',6,3);

/* ============================================================
   7) INSTRUCTORES (6)
   - Se crean usando las primeras 6 personas insertadas (instructores)
   - Esto los diferencia de alumnos (que irán en tabla alumnos)
   ============================================================ */
INSERT INTO instructores (fecha_certificacion, estado, id_persona) VALUES
                                                                      ('2016-03-10', 1, 1),
                                                                      ('2017-08-22', 1, 2),
                                                                      ('2015-11-05', 1, 3),
                                                                      ('2018-01-15', 1, 4),
                                                                      ('2014-06-30', 1, 5),
                                                                      ('2016-09-12', 1, 6);

/* ============================================================
   8) ALUMNOS (24)
   - Usamos las personas desde id_personas = 7 hasta 30
   - (porque 1..6 quedaron para instructores “solo instructores”)
   ============================================================ */
INSERT INTO alumnos (id_persona) VALUES
                                      (7),(8),(9),(10),(11),(12),(13),(14),
                                      (15),(16),(17),(18),(19),(20),(21),(22),
                                      (23),(24),(25),(26),(27),(28),(29),(30);

/* ============================================================
   9) TIPOS DE CLASE (15)
   ============================================================ */
INSERT INTO tipos_clases (tipo, descripcion) VALUES
                                                 ('Técnica','Trabajo técnico por nivel.'),
                                                 ('Formas','Práctica de formas y sets.'),
                                                 ('Combate','Sparring controlado y táctico.'),
                                                 ('Condición','Preparación física general.'),
                                                 ('Defensa Personal','Aplicación práctica de técnicas.'),
                                                 ('Armas (teoría)','Seguridad, conceptos y reglas.'),
                                                 ('Armas (práctica)','Trabajo con implementos seguros.'),
                                                 ('Niños','Clase lúdica para niños.'),
                                                 ('Juvenil','Clase para adolescentes.'),
                                                 ('Adultos','Clase para adultos.'),
                                                 ('Mixta','Grupos mixtos por edad.'),
                                                 ('Seminario','Sesión especial con foco temático.'),
                                                 ('Evaluación','Evaluación interna.'),
                                                 ('Repaso','Repaso general del programa.'),
                                                 ('Clínica','Entrenamiento intensivo.');

/* ============================================================
   10) ESTADO DE CLASES (15)
   ============================================================ */
INSERT INTO estado_clases (estado, descripcion) VALUES
                                                    ('Programada','Clase planificada.'),
                                                    ('Confirmada','Clase confirmada.'),
                                                    ('En curso','Clase en ejecución.'),
                                                    ('Finalizada','Clase terminada.'),
                                                    ('Suspendida','Clase suspendida.'),
                                                    ('Reprogramada','Clase reprogramada.'),
                                                    ('Cancelada','Clase cancelada.'),
                                                    ('Pendiente','Pendiente de confirmación.'),
                                                    ('Cerrada','Cerrada administrativamente.'),
                                                    ('Abierta','Disponible para alumnos.'),
                                                    ('Completa','Sin cupos disponibles.'),
                                                    ('Con cupos','Con cupos disponibles.'),
                                                    ('Sólo invitación','Acceso restringido.'),
                                                    ('Exhibición','Clase demostrativa.'),
                                                    ('Intensiva','Bloque intensivo de entrenamiento.');

/* ============================================================
   11) CLASES (15)
   - enfoque_tecnico es NOT NULL, aquí lo usamos como texto claro
   - id_tipoclase y id_estado_clases referencian sus catálogos
   ============================================================ */
INSERT INTO clases (id_tipoclase, enfoque_tecnico, id_estado_clase) VALUES
                                                                         (1, 'Bloqueos y contraataques (básico)', 4),
                                                                         (1, 'Control de distancia y ángulos', 4),
                                                                         (2, 'Forma 1 y Set básico', 4),
                                                                         (2, 'Forma 2 + transiciones', 4),
                                                                         (3, 'Combate: timing y guardia', 2),
                                                                         (3, 'Combate: desplazamiento y entrada', 2),
                                                                         (4, 'Condición: fuerza general', 4),
                                                                         (4, 'Condición: resistencia', 4),
                                                                         (5, 'Defensa personal: agarres', 1),
                                                                         (5, 'Defensa personal: patadas', 1),
                                                                         (8, 'Niños: coordinación y disciplina', 4),
                                                                         (9, 'Juvenil: técnica + condición', 4),
                                                                         (10,'Adultos: técnica avanzada', 2),
                                                                         (14,'Repaso general por grados', 1),
                                                                         (12,'Seminario: conceptos de Kenpo', 2);

/* ============================================================
   12) ASISTENCIAS (mínimo 15)
   - Para dar más “vida” al modelo, creamos 30 asistencias
   - Relacionamos: clase (1..15), alumno (1..24), instructor (1..6)
   - Nota: alumnos.id_alumnos se autogeneró en orden; aquí asumimos 1..24
   ============================================================ */
INSERT INTO asistencias (hora_inicio, hora_fin, fecha, id_clase, id_alumno, id_instructor) VALUES
                                                                                               ('18:00:00','19:00:00','2026-01-06', 1,  1, 1),
                                                                                               ('18:00:00','19:00:00','2026-01-06', 1,  2, 1),
                                                                                               ('18:00:00','19:00:00','2026-01-07', 2,  3, 2),
                                                                                               ('18:00:00','19:00:00','2026-01-07', 2,  4, 2),
                                                                                               ('18:00:00','19:00:00','2026-01-08', 3,  5, 1),
                                                                                               ('18:00:00','19:00:00','2026-01-08', 3,  6, 1),
                                                                                               ('18:00:00','19:00:00','2026-01-09', 4,  7, 2),
                                                                                               ('18:00:00','19:00:00','2026-01-09', 4,  8, 2),
                                                                                               ('19:00:00','20:00:00','2026-01-10', 5,  9, 3),
                                                                                               ('19:00:00','20:00:00','2026-01-10', 5, 10, 3),
                                                                                               ('19:00:00','20:00:00','2026-01-11', 6, 11, 4),
                                                                                               ('19:00:00','20:00:00','2026-01-11', 6, 12, 4),
                                                                                               ('18:00:00','19:00:00','2026-01-12', 7, 13, 5),
                                                                                               ('18:00:00','19:00:00','2026-01-12', 7, 14, 5),
                                                                                               ('18:00:00','19:00:00','2026-01-13', 8, 15, 6),
                                                                                               ('18:00:00','19:00:00','2026-01-13', 8, 16, 6),

-- Segundo bloque (para enriquecer datos)
                                                                                               ('18:00:00','19:00:00','2026-01-14', 9, 17, 1),
                                                                                               ('18:00:00','19:00:00','2026-01-14', 9, 18, 1),
                                                                                               ('18:00:00','19:00:00','2026-01-15',10, 19, 2),
                                                                                               ('18:00:00','19:00:00','2026-01-15',10, 20, 2),
                                                                                               ('10:00:00','11:00:00','2026-01-16',11, 21, 5),
                                                                                               ('10:00:00','11:00:00','2026-01-16',11, 22, 5),
                                                                                               ('10:00:00','11:00:00','2026-01-17',12, 23, 6),
                                                                                               ('10:00:00','11:00:00','2026-01-17',12, 24, 6),
                                                                                               ('20:00:00','21:00:00','2026-01-18',13,  1, 3),
                                                                                               ('20:00:00','21:00:00','2026-01-18',13,  2, 3),
                                                                                               ('20:00:00','21:00:00','2026-01-19',14,  3, 4),
                                                                                               ('20:00:00','21:00:00','2026-01-19',14,  4, 4),
                                                                                               ('20:00:00','21:00:00','2026-01-20',15,  5, 5),
                                                                                               ('20:00:00','21:00:00','2026-01-20',15,  6, 5);

/* ============================================================
   13) MATRÍCULAS (mínimo 15)
   - Creamos 24 matrículas (una por alumno) para más realismo
   - estado: 'vigente' o 'morosa' o 'finalizada'
   ============================================================ */
INSERT INTO matriculas (monto, fecha, vigencia, arancel, num_cuotas, id_alumno, estado) VALUES
                                                                                           (20000,'2026-01-02','2026-12-31',240000,12, 1,'vigente'),
                                                                                           (20000,'2026-01-02','2026-12-31',240000,12, 2,'vigente'),
                                                                                           (20000,'2026-01-03','2026-12-31',240000,12, 3,'morosa'),
                                                                                           (20000,'2026-01-03','2026-12-31',240000,12, 4,'vigente'),
                                                                                           (20000,'2026-01-04','2026-12-31',240000,12, 5,'vigente'),
                                                                                           (20000,'2026-01-04','2026-12-31',240000,12, 6,'vigente'),
                                                                                           (20000,'2026-01-05','2026-12-31',240000,12, 7,'vigente'),
                                                                                           (20000,'2026-01-05','2026-12-31',240000,12, 8,'finalizada'),
                                                                                           (20000,'2026-01-06','2026-12-31',240000,12, 9,'vigente'),
                                                                                           (20000,'2026-01-06','2026-12-31',240000,12,10,'vigente'),
                                                                                           (20000,'2026-01-07','2026-12-31',240000,12,11,'vigente'),
                                                                                           (20000,'2026-01-07','2026-12-31',240000,12,12,'morosa'),
                                                                                           (20000,'2026-01-08','2026-12-31',240000,12,13,'vigente'),
                                                                                           (20000,'2026-01-08','2026-12-31',240000,12,14,'vigente'),
                                                                                           (20000,'2026-01-09','2026-12-31',240000,12,15,'vigente'),
                                                                                           (20000,'2026-01-09','2026-12-31',240000,12,16,'vigente'),
                                                                                           (20000,'2026-01-10','2026-12-31',240000,12,17,'vigente'),
                                                                                           (20000,'2026-01-10','2026-12-31',240000,12,18,'vigente'),
                                                                                           (20000,'2026-01-11','2026-12-31',240000,12,19,'morosa'),
                                                                                           (20000,'2026-01-11','2026-12-31',240000,12,20,'vigente'),
                                                                                           (20000,'2026-01-12','2026-12-31',240000,12,21,'vigente'),
                                                                                           (20000,'2026-01-12','2026-12-31',240000,12,22,'vigente'),
                                                                                           (20000,'2026-01-13','2026-12-31',240000,12,23,'vigente'),
                                                                                           (20000,'2026-01-13','2026-12-31',240000,12,24,'vigente');

/* ============================================================
   14) MENSUALIDADES (mínimo 15)
   - Creamos 24 mensualidades (cuota 1) asociadas a las 24 matrículas
   - id_matricula asumimos autoincrement 1..24 según inserción anterior
   ============================================================ */
INSERT INTO mensualidades (cuota_n, monto, fecha, id_matricula) VALUES
                                                                    (1,20000,'2026-02-05', 1),
                                                                    (1,20000,'2026-02-05', 2),
                                                                    (1,20000,'2026-02-05', 3),
                                                                    (1,20000,'2026-02-05', 4),
                                                                    (1,20000,'2026-02-05', 5),
                                                                    (1,20000,'2026-02-05', 6),
                                                                    (1,20000,'2026-02-05', 7),
                                                                    (1,20000,'2026-02-05', 8),
                                                                    (1,20000,'2026-02-05', 9),
                                                                    (1,20000,'2026-02-05',10),
                                                                    (1,20000,'2026-02-05',11),
                                                                    (1,20000,'2026-02-05',12),
                                                                    (1,20000,'2026-02-05',13),
                                                                    (1,20000,'2026-02-05',14),
                                                                    (1,20000,'2026-02-05',15),
                                                                    (1,20000,'2026-02-05',16),
                                                                    (1,20000,'2026-02-05',17),
                                                                    (1,20000,'2026-02-05',18),
                                                                    (1,20000,'2026-02-05',19),
                                                                    (1,20000,'2026-02-05',20),
                                                                    (1,20000,'2026-02-05',21),
                                                                    (1,20000,'2026-02-05',22),
                                                                    (1,20000,'2026-02-05',23),
                                                                    (1,20000,'2026-02-05',24);

/* ============================================================
   15) EXÁMENES (mínimo 15)
   - Creamos 15 exámenes para alumnos 1..15
   - Instructor rotativo 1..6
   - grado_postulado es FK a grados (ej: alumno postula al siguiente grado)
   ============================================================ */
INSERT INTO examenes (fecha, aprobado, valor, realizado, grado_postulado, id_alumno, id_instructor) VALUES
                                                                                                        ('2026-01-10',1,15000,1, 2,  1,1),
                                                                                                        ('2026-01-10',1,15000,1, 2,  2,1),
                                                                                                        ('2026-01-11',0,15000,1, 3,  3,2),
                                                                                                        ('2026-01-11',1,15000,1, 3,  4,2),
                                                                                                        ('2026-01-12',1,18000,1, 4,  5,3),
                                                                                                        ('2026-01-12',0,18000,1, 4,  6,3),
                                                                                                        ('2026-01-13',1,20000,1, 5,  7,4),
                                                                                                        ('2026-01-13',1,20000,1, 5,  8,4),
                                                                                                        ('2026-01-14',1,22000,1, 6,  9,5),
                                                                                                        ('2026-01-14',0,22000,1, 6, 10,5),
                                                                                                        ('2026-01-15',1,25000,1, 7, 11,6),
                                                                                                        ('2026-01-15',1,25000,1, 7, 12,6),
                                                                                                        ('2026-01-16',1,28000,1, 8, 13,1),
                                                                                                        ('2026-01-16',0,28000,1, 8, 14,2),
                                                                                                        ('2026-01-17',1,30000,1, 9, 15,3);

/* ============================================================
   16) PAGOS EXTRAS (mínimo 15)
   - Se asocian a exámenes (1..15) y a matrículas (del mismo alumno 1..15)
   - cinturones: true/false según corresponda
   - id_matricula: para alumno N es matrícula N (por orden de inserción)
   ============================================================ */
INSERT INTO pagos_extras (cinturon, id_examen, id_matricula) VALUES
                                                                   (1,  1,  1),
                                                                   (1,  2,  2),
                                                                   (0,  3,  3),
                                                                   (1,  4,  4),
                                                                   (0,  5,  5),
                                                                   (1,  6,  6),
                                                                   (1,  7,  7),
                                                                   (0,  8,  8),
                                                                   (1,  9,  9),
                                                                   (0, 10, 10),
                                                                   (1, 11, 11),
                                                                   (0, 12, 12),
                                                                   (1, 13, 13),
                                                                   (1, 14, 14),
                                                                   (0, 15, 15);

/* ============================================================
   17) DETALLES DE PAGO (mínimo 15)
   - Aquí diferenciamos explícitamente:
     A) 10 pagos SOLO de mensualidad (id_pago_extra = NULL)
     B) 5 pagos SOLO extras (id_mensualidad = NULL)
   - Así se ven dos “flujos” distintos en consultas.
   ============================================================ */

-- A) 10 pagos de mensualidad: mensualidades 1..10
INSERT INTO detalles_pago (monto, fecha, medio_pago, id_mensualidad, id_pago_extra) VALUES
                                                                                        (20000,'2026-02-05','Transferencia', 1, NULL),
                                                                                        (20000,'2026-02-05','Efectivo',      2, NULL),
                                                                                        (20000,'2026-02-05','Tarjeta',       3, NULL),
                                                                                        (20000,'2026-02-06','Transferencia', 4, NULL),
                                                                                        (20000,'2026-02-06','Efectivo',      5, NULL),
                                                                                        (20000,'2026-02-06','Tarjeta',       6, NULL),
                                                                                        (20000,'2026-02-07','Transferencia', 7, NULL),
                                                                                        (20000,'2026-02-07','Efectivo',      8, NULL),
                                                                                        (20000,'2026-02-07','Tarjeta',       9, NULL),
                                                                                        (20000,'2026-02-08','Transferencia',10, NULL);

-- B) 5 pagos extras: pagos_extras 1..5
INSERT INTO detalles_pago (monto, fecha, medio_pago, id_mensualidad, id_pago_extra) VALUES
                                                                                        (15000,'2026-01-10','Efectivo',      NULL, 1),
                                                                                        (15000,'2026-01-10','Transferencia',NULL, 2),
                                                                                        (15000,'2026-01-11','Tarjeta',      NULL, 3),
                                                                                        (15000,'2026-01-11','Efectivo',     NULL, 4),
                                                                                        (18000,'2026-01-12','Transferencia',NULL, 5);

/* ============================================================
   FIN DEL POBLADO

   CHECKS recomendados (ejecútalos para validar integridad/coherencia):

   1) Conteos básicos:
      SELECT 'kenpo_escuelas' tabla, COUNT(*) c FROM kenpo_escuelas
      UNION ALL SELECT 'grados', COUNT(*) FROM grados
      UNION ALL SELECT 'existencias', COUNT(*) FROM existencias
      UNION ALL SELECT 'tecnicas_defensa', COUNT(*) FROM tecnicas_defensa
      UNION ALL SELECT 'set_formas', COUNT(*) FROM set_formas
      UNION ALL SELECT 'personas', COUNT(*) FROM personas
      UNION ALL SELECT 'alumnos', COUNT(*) FROM alumnos
      UNION ALL SELECT 'instructores', COUNT(*) FROM instructores
      UNION ALL SELECT 'tipos_clases', COUNT(*) FROM tipos_clases
      UNION ALL SELECT 'estado_clases', COUNT(*) FROM estado_clases
      UNION ALL SELECT 'clases', COUNT(*) FROM clases
      UNION ALL SELECT 'asistencias', COUNT(*) FROM asistencias
      UNION ALL SELECT 'examenes', COUNT(*) FROM examenes
      UNION ALL SELECT 'matriculas', COUNT(*) FROM matriculas
      UNION ALL SELECT 'mensualidades', COUNT(*) FROM mensualidades
      UNION ALL SELECT 'pagos_extras', COUNT(*) FROM pagos_extras
      UNION ALL SELECT 'detalles_pago', COUNT(*) FROM detalles_pago;

   2) Diferenciar roles:
      -- Personas que son instructores
      SELECT p.id_persona, p.nombres, p.apellido_1
      FROM instructores i JOIN personas p ON p.id_persona=i.id_persona;

      -- Personas que son alumnos
      SELECT p.id_persona, p.nombres, p.apellido_1
      FROM alumnos a JOIN personas p ON p.id_persona=a.id_persona;

   3) Pagos solo mensualidad vs solo extras:
      SELECT
        SUM(id_mensualidad IS NOT NULL AND id_pago_extra IS NULL) AS solo_mensualidad,
        SUM(id_mensualidad IS NULL AND id_pago_extra IS NOT NULL) AS solo_extra,
        SUM(id_mensualidad IS NOT NULL AND id_pago_extra IS NOT NULL) AS mixto
      FROM detalles_pago;

   4) Asistencias con contexto:
      SELECT a.fecha, a.hora_inicio, c.enfoque_tecnico,
             al.id_alumno,
             pin.nombres AS instructor_nombre
      FROM asistencias a
      JOIN clases c ON c.id_clase = a.id_clase
      JOIN alumnos al ON al.id_alumno = a.id_alumno
      JOIN instructor i ON i.id_instructor = a.id_instructor
      JOIN personas pin ON pin.id_persona = i.id_persona
      ORDER BY a.fecha, a.hora_inicio;

   ============================================================ */