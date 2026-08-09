-- =============================================================================
-- SCRIPT SQL: GESTIÓN DE ALOJAMIENTOS TURÍSTICOS (CONSULTAS CRUD Y JOINS)
-- =============================================================================

-- 01. INSERT: Insertar propietario
-- Agregar un nuevo propietario
INSERT INTO Propietarios (nombre, apellido, email, telefono)
VALUES ('Carlos', 'Gómez', 'carlos.gomez@example.com', '+34600112233');

-- 02. INSERT: Insertar alojamiento
-- Crear alojamiento vinculado al propietario creado previamente
INSERT INTO Alojamientos (id_propietario, nombre, descripcion, direccion, precio_noche, estado)
VALUES (1, 'Villa Sol y Mar', 'Hermosa villa cerca de la playa', 'Calle del Mar 123', 120.00, 'activo');

-- 03. INSERT: Huésped y reserva
-- Registrar un nuevo huésped y crear una reserva vinculada
INSERT INTO Huespedes (nombre, apellido, email, pais_origen)
VALUES ('Ana', 'Martínez', 'ana.martinez@example.com', 'España');

INSERT INTO Reservas (id_alojamiento, id_huesped, fecha_inicio, fecha_fin, estado)
VALUES (1, 1, '2026-09-01', '2026-09-07', 'confirmada');

-- 04. INSERT: Insertar pago
-- Registrar el pago correspondiente a la reserva
INSERT INTO Pagos (id_reserva, monto, fecha_pago, metodo_pago)
VALUES (1, 720.00, '2026-08-10 10:30:00', 'tarjeta');

-- 05. SELECT: Alojamientos activos
-- Filtrar alojamientos que estén activos
SELECT id_alojamiento, nombre, precio_noche, estado
FROM Alojamientos
WHERE estado = 'activo';

-- 06. SELECT: Huéspedes por país
-- Filtrar huéspedes por su nacionalidad
SELECT id_huesped, nombre, apellido, email, pais_origen
FROM Huespedes
WHERE pais_origen = 'España';

-- 07. SELECT: Reservas por fechas
-- Obtener reservas en un rango de fechas utilizando BETWEEN
SELECT id_reserva, id_alojamiento, id_huesped, fecha_inicio, fecha_fin, estado
FROM Reservas
WHERE fecha_inicio BETWEEN '2026-09-01' AND '2026-09-30';

-- 08. UPDATE: Actualizar precio
-- Modificar el precio por noche de un alojamiento específico
UPDATE Alojamientos
SET precio_noche = 135.00
WHERE id_alojamiento = 1;

-- 09. UPDATE: Estado reserva
-- Actualizar el estado de una reserva
UPDATE Reservas
SET estado = 'completada'
WHERE id_reserva = 1;

-- 10. DELETE: Eliminar reseña
-- Eliminar una reseña específica mediante DELETE WHERE
DELETE FROM Resenas
WHERE id_resena = 1;

-- 11. JOIN: Reservas + huésped
-- Realizar INNER JOIN para listar reservas junto con los datos del huésped
SELECT 
    r.id_reserva,
    r.fecha_inicio,
    r.fecha_fin,
    r.estado,
    h.nombre,
    h.apellido,
    h.email
FROM Reservas r
INNER JOIN Huespedes h ON r.id_huesped = h.id_huesped;

-- 12. JOIN: Alojamiento completo
-- INNER JOIN múltiple para mostrar alojamiento, propietario y reservas
SELECT 
    a.id_alojamiento,
    a.nombre AS alojamiento,
    p.nombre AS propietario_nombre,
    p.apellido AS propietario_apellido,
    r.id_reserva,
    r.fecha_inicio,
    r.fecha_fin
FROM Alojamientos a
INNER JOIN Propietarios p ON a.id_propietario = p.id_propietario
INNER JOIN Reservas r ON a.id_alojamiento = r.id_alojamiento;

-- 13. JOIN: Pagos + reservas
-- JOIN combinado entre pagos, reservas, alojamientos y huéspedes
SELECT 
    pg.id_pago,
    pg.monto,
    pg.fecha_pago,
    r.id_reserva,
    a.nombre AS alojamiento,
    CONCAT(h.nombre, ' ', h.apellido) AS huesped
FROM Pagos pg
INNER JOIN Reservas r ON pg.id_reserva = r.id_reserva
INNER JOIN Alojamientos a ON r.id_alojamiento = a.id_alojamiento
INNER JOIN Huespedes h ON r.id_huesped = h.id_huesped;

-- 14. LEFT JOIN: Sin reseñas
-- Obtener alojamientos incluyendo los que no tienen reseñas (valores NULL)
SELECT 
    a.id_alojamiento,
    a.nombre,
    rs.id_resena,
    rs.calificacion,
    rs.comentario
FROM Alojamientos a
LEFT JOIN Resenas rs ON a.id_alojamiento = rs.id_alojamiento
WHERE rs.id_resena IS NULL;

-- 15. LEFT JOIN: Sin reservas
-- Filtrar alojamientos que actualmente no tienen reservas registradas
SELECT 
    a.id_alojamiento,
    a.nombre,
    a.direccion,
    a.precio_noche
FROM Alojamientos a
LEFT JOIN Reservas r ON a.id_alojamiento = r.id_alojamiento
WHERE r.id_reserva IS NULL;

-- 16. AGG: Total ingresos
-- Calcular el total de ingresos por pagos utilizando SUM
SELECT SUM(monto) AS total_ingresos
FROM Pagos;

-- 17. AGG: Promedio rating
-- Obtener la calificación promedio global o por alojamiento usando AVG
SELECT 
    id_alojamiento,
    AVG(calificacion) AS promedio_calificacion
FROM Resenas
GROUP BY id_alojamiento;

-- 18. AGG: Top alojamientos
-- Obtener los alojamientos con mayor cantidad de reservas usando COUNT y LIMIT
SELECT 
    a.id_alojamiento,
    a.nombre,
    COUNT(r.id_reserva) AS total_reservas
FROM Alojamientos a
INNER JOIN Reservas r ON a.id_alojamiento = r.id_alojamiento
GROUP BY a.id_alojamiento, a.nombre
ORDER BY total_reservas DESC
LIMIT 5;

-- 19. HAVING: Más de 3 reservas
-- Filtrar los huéspedes que hayan realizado más de 3 reservas usando GROUP BY y HAVING
SELECT 
    h.id_huesped,
    h.nombre,
    h.apellido,
    COUNT(r.id_reserva) AS total_reservas
FROM Huespedes h
INNER JOIN Reservas r ON h.id_huesped = r.id_huesped
GROUP BY h.id_huesped, h.nombre, h.apellido
HAVING COUNT(r.id_reserva) > 3;

-- 20. Subconsulta: Alojamiento más caro
-- Encontrar el o los alojamientos con el precio por noche más alto mediante una subconsulta
SELECT 
    id_alojamiento,
    nombre,
    precio_noche
FROM Alojamientos
WHERE precio_noche = (SELECT MAX(precio_noche) FROM Alojamientos);