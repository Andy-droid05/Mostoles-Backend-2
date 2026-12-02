/* Ejercicio # 1 de 1 de diciembre */

drop database if exists Cursores;
create database Cursores;
use Cursores;

create table alumnos (id int unsigned primary key,
                      nombre varchar(50),
                      apellido1 varchar(50),
                      apellido2 varchar(50),
                      fecha_nacimiento date);
                      
alter table alumnos add column edad int;

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `actualizar_columna_edad`()
BEGIN
     declare done int default false;
     declare v_id int;
     declare v_edad int;
     declare v_fecha_nacimiento date;
     declare cur_alumnos cursor for select id, fecha_nacimiento 
     from alumnos where fecha_nacimiento is not null;
	 declare continue handler for not found set done = true;
     
     open cur_alumnos;
     
     read_edades: loop
     fetch cur_alumnos into v_id, v_fecha_nacimiento;
     if done then
        leave read_edades;
	 end if;
     
     set v_edad = timestampdiff(year,v_fecha_nacimiento,curdate());
     
     update alumnos
     set edad = v_edad
     where id = v_id;
     end loop read_edades;
     
     close cur_alumnos;
     

END$$
DELIMITER ;

CALL `Cursores`.`actualizar_columna_edad`();


/* Ejercicio # 2 de 1 de diciembre */

alter table alumnos add column email varchar(50);




