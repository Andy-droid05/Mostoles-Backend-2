/* Ejercicio # 1 de 1 de diciembre */

drop schema if exists Cursores;
create schema Cursores;
use Cursores;

drop table if exists alumnos;

CREATE TABLE `alumnos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) NOT NULL,
  `apellido1` varchar(50) NOT NULL,
  `apellido2` varchar(50) NOT NULL,
  `fecha_nacimiento` date NOT NULL,
  PRIMARY KEY (`id`));
  
  -- Agregar 4 registros a la tabla
INSERT INTO `Cursores`.`alumnos` (`nombre`, `apellido1`, `apellido2`, `fecha_nacimiento`)
     VALUES ('Lucía', 'Fernández', 'Gómez', '1989-04-23'),
            ('Alejandro', 'Ruiz', 'Serrano', '1996-11-07'),
		    ('Sofía', 'Martín', 'Vázquez', '2001-02-19'),
            ('Daniel', 'Jiménez', 'Castro', '1982-08-30');

table alumnos;

ALTER TABLE `Cursores`.`alumnos` 
ADD COLUMN `edad` INT NOT NULL AFTER `fecha_nacimiento`;

-- function calcular_edad

USE `Cursores`;
DROP function IF EXISTS `calcular_edad`;

DELIMITER $$
USE `Cursores`$$
CREATE FUNCTION `calcular_edad` (fecha date)
RETURNS INTEGER
deterministic
BEGIN 
	RETURN timestampdiff(year, fecha, curdate());
END$$

DELIMITER ;

-- Comprobando la funcion
set @fecha_de_nacimiento = '1963-1-22';

select `Cursores`.`calcular_edad`(@fecha_de_nacimiento);

-- Creacion del SP actualizar_columna_edad
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `actualizar_columna_edad`()
BEGIN
    declare idAlumno int;
    declare fechaNacimiento date;
    declare done boolean default false;
    declare cursor_1 cursor for select id, fecha_nacimiento from alumnos;
    declare continue handler for not found set done = true;
    
    open cursor_1;
    
    bucle: loop
	    fetch cursor_1 into idAlumno, fechaNacimiento;
        
        if done then
            leave bucle;
        end if;
        
        update alumnos set edad = calcular_edad(fechaNacimiento) where id = idAlumno;
        
    end loop bucle;
    
    close cursor_1;
END$$
DELIMITER ;

CALL `Cursores`.`actualizar_columna_edad`();
table alumnos;

/* Ejercicio # 2*/

ALTER TABLE `Cursores`.`alumnos` 
ADD COLUMN `email` VARCHAR(45) NOT NULL AFTER `edad`;

DROP PROCEDURE IF EXISTS crear_email;
DELIMITER $$
CREATE PROCEDURE crear_email(
	IN nombre VARCHAR(20),
    IN apellido1 VARCHAR(20),
    IN apellido2 VARCHAR(20),
    IN dominio VARCHAR(20),
    OUT email VARCHAR(50)
)
BEGIN
	SET email = LOWER(CONCAT(
			SUBSTRING(nombre, 1, 1),
            SUBSTRING(apellido1, 1, 3),
            IF (apellido2 IS NULL, '', SUBSTRING(apellido2, 1, 3)),
            '@',
            dominio
		));
END $$
DELIMITER ;

DROP PROCEDURE IF EXISTS actualizar_columna_email;
DELIMITER $$
CREATE PROCEDURE actualizar_columna_email(IN dominio VARCHAR(20))
BEGIN
	DECLARE done BOOLEAN DEFAULT FALSE;
	DECLARE id_ INT UNSIGNED;
    DECLARE nombre_, apellido1_, apellido2_ VARCHAR(20);
    DECLARE new_email VARCHAR(50);
    DECLARE c CURSOR FOR SELECT id, nombre, apellido1, apellido2 FROM alumnos;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    DECLARE CONTINUE HANDLER FOR SQLSTATE '23000' BEGIN END;
        
    OPEN c;
      
	REPEAT
		FETCH c INTO id_, nombre_, apellido1_, apellido2_;
		
		IF NOT done THEN
			CALL crear_email(nombre_, apellido1_, apellido2_, dominio, new_email);
			UPDATE alumnos SET email = new_email WHERE id = id_;
		END IF;
	UNTIL done
    END REPEAT;
    
    CLOSE c;
END $$
DELIMITER ;

CALL actualizar_columna_email("cursobackend.com");
TABLE alumnos;

/* Ejercicio # 3*/

DROP PROCEDURE IF EXISTS `crear_lista_emails_alumnos`;

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `crear_lista_emails_alumnos`()
BEGIN
    select group_concat(email separator ';') `Lista de emails`
    from alumnos;
END$$
DELIMITER ;

CALL `cursores`.`crear_lista_emails_alumnos`();
























