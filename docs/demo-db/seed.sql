-- Datos de demostración para PortLogV2 (todos inventados).
--
-- Uso:
--   1. Levantar ApiPortLogV2 con la cadena "con" apuntando a LocalDB
--      (ver docs/demo-db/connectionStrings.ejemplo.config) y abrir http://localhost:58963/api/Importaciones
--      una vez: Entity Framework (Code First) crea la base y las tablas.
--   2. Correr este script sobre esa base:
--      sqlcmd -S "(localdb)\MSSQLLocalDB" -d PortLogV2Demo -f 65001 -i docs\demo-db\seed.sql
--
-- Se puede correr varias veces: primero borra los datos que haya.
-- Usuarios de prueba (contraseñas en texto plano, como las guarda la app):
--   cédula 1234567 / contraseña Demo1234 / rol Almacen (puede registrar salidas)
--   cédula 7654321 / contraseña Demo1234 / rol Admin

SET NOCOUNT ON;

DELETE FROM Importacion;
DELETE FROM Producto;
DELETE FROM Cliente;
DELETE FROM Usuario;

INSERT INTO Usuario (CI, Password, Rol) VALUES
('1234567', 'Demo1234', 'Almacen'),
('7654321', 'Demo1234', 'Admin');

-- Los RUT tienen 12 dígitos (lo exige Cliente.Validar) y son ficticios.
INSERT INTO Cliente (Rut, Nombre) VALUES
('210000000011', 'Importadora Ejemplo S.A.'),
('210000000022', 'Distribuidora Del Puerto Ficticia S.R.L.'),
('210000000033', 'Comercial Demo Ltda.');

INSERT INTO Producto (Codigo, Nombre, Peso, Cliente_Rut) VALUES
('100001', 'Café en grano (bolsas 60 kg)', 60.00, '210000000011'),
('100002', 'Aceite de oliva (cajas)', 12.50, '210000000011'),
('200001', 'Neumáticos de auto', 9.80, '210000000022'),
('200002', 'Repuestos de motor', 25.00, '210000000022'),
('300001', 'Electrodomésticos chicos', 7.30, '210000000033'),
('300002', 'Telas de algodón (rollos)', 40.00, '210000000033');

-- Importaciones almacenadas (sin salida) y algunas ya retiradas.
INSERT INTO Importacion (FchIngreso, FchSalidaPrevista, Cantidad, Precio, Almacenado, MatriculaCamion, CedulaEncargado, FechaSalidaFinal, Producto_Codigo) VALUES
('2026-10-01', '2026-11-15', 120, 350.00, 1, NULL, NULL, NULL, '100001'),
('2026-10-05', '2026-12-01', 300, 45.90, 1, NULL, NULL, NULL, '100002'),
('2026-10-12', '2026-12-20', 80, 120.00, 1, NULL, NULL, NULL, '200001'),
('2026-11-02', '2027-01-10', 40, 980.00, 1, NULL, NULL, NULL, '200002'),
('2026-11-10', '2027-01-25', 200, 75.00, 1, NULL, NULL, NULL, '300001'),
('2026-09-01', '2026-10-15', 60, 210.00, 0, 'ABC 1234', '1234567', '2026-10-14', '300002'),
('2026-09-10', '2026-10-30', 150, 330.00, 0, 'XYZ 9876', '1234567', '2026-10-29', '100001');

SELECT 'Clientes' AS Tabla, COUNT(*) AS Filas FROM Cliente
UNION ALL SELECT 'Productos', COUNT(*) FROM Producto
UNION ALL SELECT 'Importaciones', COUNT(*) FROM Importacion
UNION ALL SELECT 'Usuarios', COUNT(*) FROM Usuario;
