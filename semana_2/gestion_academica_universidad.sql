/*Leonardo Ayala Perez......*/

CREATE DATABASE gestion_academica_universidad;

/*1. Diseño inicial y creación de la base de datos:*/
create table estudiantes(
	id serial primary key,
	nombre_completo varchar(255),
	correo_electronico varchar(200),
	genero boolean,
	identificacion  varchar(100) unique,
	carrera varchar(200),
	fecha_nacimiento date,
	fecha_ingreso date
);

create table docentes(
	id serial primary key,
	nombre_completo varchar(255),
	correo_institucional varchar(200),
	departamento_academico varchar(200),
	anios_experiencia int
);

create table cursos(
	id serial primary key,
	nombre varchar(255),
	codigo int unique,
	creditos decimal,
	semestre int,
	id_docente integer not null,

	CONSTRAINT fk_cursos_docentes
		foreign key (id_docente) references docentes(id)
);

create table inscripciones(
	id serial primary key,
	id_estudiante integer not null,
	id_curso integer not null,
	fecha_inscripcion date not null,
	calificacion_final decimal,

	CONSTRAINT fk_inscripciones_estudiante
		foreign key (id_estudiante) references estudiantes(id),

	CONSTRAINT fk_inscripciones_curso
		foreign key (id_curso) references cursos(id)
);

ALTER TABLE estudiantes
ALTER COLUMN genero TYPE CHAR(1);

ALTER TABLE estudiantes
ADD CONSTRAINT chk_genero
CHECK (genero IN ('M', 'F'));

ALTER TABLE cursos
ALTER COLUMN codigo TYPE VARCHAR(20);

ALTER TABLE estudiantes
ALTER COLUMN nombre_completo SET NOT NULL,
ALTER COLUMN correo_electronico SET NOT NULL,
ALTER COLUMN genero SET NOT NULL,
ALTER COLUMN carrera SET NOT NULL,
ALTER COLUMN fecha_nacimiento SET NOT NULL,
ALTER COLUMN fecha_ingreso SET NOT NULL;

ALTER TABLE docentes
ALTER COLUMN nombre_completo SET NOT NULL,
ALTER COLUMN correo_institucional SET NOT NULL,
ALTER COLUMN departamento_academico SET NOT NULL,
ALTER COLUMN anios_experiencia SET NOT NULL;

ALTER TABLE cursos
ALTER COLUMN nombre SET NOT NULL,
ALTER COLUMN codigo SET NOT NULL,
ALTER COLUMN creditos SET NOT NULL,
ALTER COLUMN semestre SET NOT NULL;

ALTER TABLE inscripciones
ALTER COLUMN calificacion_final SET NOT NULL;

/*2. Inserción de datos: */
INSERT INTO estudiantes (nombre_completo,correo_electronico,genero,identificacion,carrera,fecha_nacimiento,fecha_ingreso)
VALUES('Sara López', 'sara.lopez@gmail.com', 'F', '1001001001', 'Ingeniería de Sistemas', '2003-05-14', '2023-01-23'),
('Leonardo Rojas', 'leonardo.rojas@gmail.com', 'M', '1001001002', 'Ingeniería Industrial', '2002-11-08', '2022-07-18'),
('Daniela Ortiz', 'daniela.ortiz@gmail.com', 'F', '1001001003', 'Administración de Empresas', '2004-03-22', '2024-01-29'),
('Natalia Gómez', 'natalia.gomez@gmail.com', 'F', '1001001004', 'Contaduría Pública', '2003-08-10', '2023-07-24'),
('Camila Santiago', 'camila.santiago@gmail.com', 'F', '1001001005', 'Ingeniería de Sistemas', '2002-12-02', '2022-01-31');

select * from estudiantes;

INSERT INTO docentes ( nombre_completo, correo_institucional, departamento_academico, anios_experiencia) 
VALUES('Carlos Mendoza', 'c.mendoza@universidad.edu', 'Ingeniería', 15),
('Laura Pérez', 'l.perez@universidad.edu', 'Administración', 10),
('Miguel Ramírez', 'm.ramirez@universidad.edu', 'Ciencias Básicas', 18);

select * from docentes;

INSERT INTO cursos ( nombre,codigo,  creditos,semestre,id_docente)
VALUES('Bases de Datos', 'BD101', 4, 3, 1),
('Programación Web', 'PW202', 3, 4, 1),
('Gestión Empresarial', 'GE301', 3, 5, 2),
('Matemáticas Discretas', 'MD102', 4, 2, 3);

select * from cursos;

INSERT INTO inscripciones ( id_estudiante,id_curso,fecha_inscripcion, calificacion_final)
VALUES(1, 1, '2025-01-20', 4.5),
(1, 2, '2025-01-20', 4.2),
(2, 1, '2025-01-21', 3.9),
(2, 4, '2025-01-21', 4.1),
(3, 3, '2025-01-22', 4.8),
(4, 3, '2025-01-22', 3.7),
(5, 2, '2025-01-23', 4.6),
(5, 4, '2025-01-23', 4.0);

select * from inscripciones;


/*3. Consultas básicas y manipulación: */
	/*1. Listar todos los estudiantes con sus inscripciones y cursos*/
	
	SELECT
	    e.nombre_completo,
	    c.nombre AS curso,
	    i.fecha_inscripcion,
	    i.calificacion_final
	FROM estudiantes e
	JOIN inscripciones i
	    ON e.id = i.id_estudiante
	JOIN cursos c
	    ON c.id = i.id_curso;
		
	/*2. Listar cursos dictados por docentes con más de 5 años de experiencia*/

	SELECT
    c.nombre AS curso,
    d.nombre_completo AS docente,
    d.anios_experiencia
	FROM cursos c
	JOIN docentes d
	    ON c.id_docente = d.id
	WHERE d.anios_experiencia > 5;

	/*3. Promedio de calificaciones por curso*/

	SELECT
    c.nombre,
    AVG(i.calificacion_final) AS promedio
	FROM cursos c
	JOIN inscripciones i
	    ON c.id = i.id_curso
	GROUP BY c.nombre;

	/* 4. Estudiantes inscritos en más de un curso*/	

	SELECT
    e.nombre_completo,
    COUNT(i.id_curso) AS cantidad_cursos
	FROM estudiantes e
	JOIN inscripciones i
	    ON e.id = i.id_estudiante
	GROUP BY e.id, e.nombre_completo
	HAVING COUNT(i.id_curso) > 1;

	/*5. Agregar columna estado_academico*/

	ALTER TABLE estudiantes
	ADD COLUMN estado_academico VARCHAR(30);

	/*6. Eliminar un docente*/

	DELETE FROM docentes
	WHERE id = 4;

	/*7. Cursos con más de dos estudiantes inscritos*/

	SELECT
	    c.nombre,
	    COUNT(i.id_estudiante) AS estudiantes
	FROM cursos c
	JOIN inscripciones i
	    ON c.id=i.id_curso
	GROUP BY c.id,c.nombre
	HAVING COUNT(i.id_estudiante)>2;

	
/*4. Subconsultas y funciones:*/
	/*1. Estudiantes cuyo promedio sea mayor al promedio general*/

	SELECT
	    e.nombre_completo,
	    AVG(i.calificacion_final) AS promedio
	FROM estudiantes e
	JOIN inscripciones i
	    ON e.id=i.id_estudiante
	GROUP BY e.id,e.nombre_completo
	HAVING AVG(i.calificacion_final) >
	(
	    SELECT AVG(calificacion_final)
	    FROM inscripciones
	);

	/*2. Carreras con estudiantes inscritos en cursos de semestre ≥ 2*/

	SELECT DISTINCT carrera
	FROM estudiantes
	WHERE id IN
	(
	    SELECT id_estudiante
	    FROM inscripciones i
	    JOIN cursos c
	        ON i.id_curso=c.id
	    WHERE c.semestre>=2
	);

	/*3. Funciones de agregación*/

	SELECT
	    ROUND(AVG(calificacion_final),2) AS promedio_general,
	    SUM(calificacion_final) AS suma_calificaciones,
	    MAX(calificacion_final) AS nota_maxima,
	    MIN(calificacion_final) AS nota_minima,
	    COUNT(*) AS total_inscripciones
	FROM inscripciones;

	

/*5. Creación de una vista: */
	/*Crear la vista*/

	CREATE VIEW vista_historial_academico AS
	SELECT
	e.nombre_completo AS estudiante,
	c.nombre AS curso,
	d.nombre_completo AS docente,
	c.semestre,
	i.calificacion_final
	FROM estudiantes e
	JOIN inscripciones i
	ON e.id=i.id_estudiante
	JOIN cursos c
	ON c.id=i.id_curso
	JOIN docentes d
	ON d.id=c.id_docente;

	SELECT * FROM vista_historial_academico;
/*6. Control de acceso y transacciones: */
	/*1. Crear el rol*/

	CREATE ROLE revisor_academico;

	/*2. Dar permisos de lectura sobre la vista*/
	GRANT SELECT
	ON vista_historial_academico
	TO revisor_academico;

	/*3. Revocar permisos sobre inscripciones*/

	REVOKE INSERT, UPDATE, DELETE
	ON inscripciones
	FROM revisor_academico;

	/*4. Transacción*/
	BEGIN;

	UPDATE inscripciones
	SET calificacion_final=4.8
	WHERE id=1;
	
	SAVEPOINT punto1;
	
	UPDATE inscripciones
	SET calificacion_final=2.0
	WHERE id=2;
	
	ROLLBACK TO punto1;
	
	COMMIT;