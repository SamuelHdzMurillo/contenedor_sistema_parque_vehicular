-- Datos ficticios para usar el sistema en local. No borra usuarios ni roles.
USE sicv_cecyte_bcs;
SET NAMES utf8mb4;

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE comision_herramientas;
TRUNCATE TABLE comision_niveles_liquidos;
TRUNCATE TABLE comision_luces_tablero;
TRUNCATE TABLE comision_fotos;
TRUNCATE TABLE comisiones;
TRUNCATE TABLE inspeccion_luces_tablero;
TRUNCATE TABLE inspeccion_fotos;
TRUNCATE TABLE inspeccion_items;
TRUNCATE TABLE inspecciones;
TRUNCATE TABLE danio_fotos;
TRUNCATE TABLE danio_seguimiento;
TRUNCATE TABLE danios;
TRUNCATE TABLE mantenimiento_servicios;
TRUNCATE TABLE mantenimiento_fotos;
TRUNCATE TABLE mantenimientos;
TRUNCATE TABLE combustible_cargas;
TRUNCATE TABLE herramienta_reposiciones;
TRUNCATE TABLE herramientas_vehiculo;
TRUNCATE TABLE documentos;
TRUNCATE TABLE vehiculo_luces_tablero;
TRUNCATE TABLE vehiculo_luces_meta;
TRUNCATE TABLE vehiculo_fotos;
TRUNCATE TABLE vehiculo_estado_historial;
TRUNCATE TABLE vehiculo_alerta_config;
TRUNCATE TABLE vehiculos;
TRUNCATE TABLE alertas;
TRUNCATE TABLE alerta_config;
TRUNCATE TABLE auditoria;
TRUNCATE TABLE access_logs;
TRUNCATE TABLE conductores;
TRUNCATE TABLE areas;
TRUNCATE TABLE planteles;
TRUNCATE TABLE proveedores;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO planteles (clave, nombre) VALUES
('DG', 'Dirección General'),
('LP', 'Plantel La Paz'),
('CAB', 'Plantel Cabo San Lucas'),
('LOR', 'Plantel Loreto'),
('CDM', 'Plantel Ciudad Constitución');

INSERT INTO areas (clave, nombre, plantel_id) VALUES
('DG', 'Dirección General', 1),
('JUR', 'Jurídico', 1),
('TRANS', 'Departamento de Transporte', 1),
('SERV-GEN', 'Servicios Generales', 1),
('PLANTEL-LP', 'Coordinación Plantel La Paz', 2),
('ADM-LP', 'Administración La Paz', 2),
('PLANTEL-CAB', 'Coordinación Plantel Cabo San Lucas', 3),
('ADM-CAB', 'Administración Cabo San Lucas', 3),
('PLANTEL-LOR', 'Coordinación Plantel Loreto', 4),
('PLANTEL-CDM', 'Coordinación Plantel Ciudad Constitución', 5);

UPDATE users SET area_id = 1, telefono = '6121000001' WHERE id = 1;
UPDATE users SET area_id = 3, telefono = '6121000002' WHERE id = 2;
UPDATE users SET area_id = 3, telefono = '6121000003' WHERE id = 3;
UPDATE users SET area_id = 5, telefono = '6121000004' WHERE id = 4;
UPDATE users SET area_id = 6, telefono = '6121000005' WHERE id = 5;

INSERT INTO conductores (nombre, area_id, telefono) VALUES
('Lic. María González Herrera', 2, '6121110101'),
('Ing. Roberto Sánchez Díaz', 3, '6121110102'),
('Lic. Patricia Morales Cruz', 1, '6121110103'),
('Juan Pérez López', 5, '6121110104'),
('Ana Torres Vega', 7, '6121110105'),
('Carlos Mendoza Ruiz', 3, '6121110106'),
('Sofía Ramírez Castro', 9, '6121110107'),
('Miguel Ángel Ríos', 10, '6121110108');

INSERT INTO proveedores (razon_social, rfc, telefono, email, direccion, tipo) VALUES
('Taller Automotriz del Pacífico', 'TAP850101AB1', '6123001100', 'taller@pacifico.mx', 'Calle Mutualismo 120, La Paz', 'mantenimiento'),
('Gasolinera Centro La Paz', 'GCL900202XY2', '6123002200', 'centro@gaslapaz.mx', 'Blvd. Forjadores 450, La Paz', 'combustible'),
('Refacciones BCS SA de CV', 'RBS950303DE3', '6123003300', 'ventas@refaccionesbcs.mx', 'Carretera al Norte km 4, La Paz', 'ambos'),
('Llantas del Golfo', 'LDG010404FG4', '6123004400', 'contacto@llantasgolfo.mx', 'Av. Abasolo 88, La Paz', 'otro'),
('Taller Los Cabos Diesel', 'TLC120505HI5', '6241556600', 'servicio@cabosdiesel.mx', 'Calle Leona Vicario 15, Cabo San Lucas', 'mantenimiento');

INSERT INTO alerta_config (tipo, nombre, umbral_verde, umbral_amarillo, umbral_rojo, unidad, umbral_verde_dias, umbral_amarillo_dias, umbral_rojo_dias) VALUES
('cambio_aceite', 'Cambio de aceite', 5000, 2000, 500, 'km', 365, 180, 90),
('afinacion', 'Afinación', 20000, 5000, 1000, 'km', 730, 365, 180),
('llantas', 'Revisión de llantas', 40000, 10000, 2000, 'km', 1095, 730, 365),
('bateria', 'Batería', 730, 365, 90, 'dias', NULL, NULL, NULL),
('seguro', 'Póliza de seguro', 60, 30, 0, 'dias', NULL, NULL, NULL),
('tenencia', 'Tenencia', 60, 30, 0, 'dias', NULL, NULL, NULL),
('verificacion', 'Verificación vehicular', 60, 30, 0, 'dias', NULL, NULL, NULL),
('licencia', 'Licencia de conductor', 60, 30, 0, 'dias', NULL, NULL, NULL),
('tarjeta_circulacion', 'Tarjeta de circulación', 60, 30, 0, 'dias', NULL, NULL, NULL),
('factura', 'Factura', 60, 30, 0, 'dias', NULL, NULL, NULL),
('otro', 'Otro documento', 60, 30, 0, 'dias', NULL, NULL, NULL);

INSERT INTO vehiculos (
    numero_economico, marca, modelo, version, anio, color, placas, serie_vin, motor,
    tipo_combustible, capacidad_tanque, kilometraje_actual, area_id, responsable_id,
    fecha_adquisicion, estado, foto_principal, observaciones, created_by
) VALUES
('VEH-001', 'Nissan', 'NP300', 'SE', 2022, 'Blanco', 'ABC123A', '1N6AD0EV5NN123456', '2.5L', 'gasolina', 80.00, 45230, 5, 4, '2022-03-15', 'disponible', 'demo/unidad.png', 'Unidad de plantel La Paz, uso administrativo.', 1),
('VEH-002', 'Toyota', 'Hilux', 'SR', 2021, 'Gris', 'XYZ789B', '5TFJX4GN2MX654321', '2.7L', 'gasolina', 80.00, 67890, 7, 4, '2021-06-20', 'en_comision', 'demo/unidad.png', 'En comisión hacia Los Cabos.', 1),
('VEH-003', 'Chevrolet', 'Aveo', 'LT', 2020, 'Rojo', 'DEF456C', '3G1TC5CF0LL789012', '1.6L', 'gasolina', 45.00, 89120, 4, 4, '2020-01-10', 'en_mantenimiento', 'demo/unidad.png', 'Suspensión delantera en reparación.', 1),
('VEH-004', 'Ford', 'Transit', 'Custom', 2023, 'Blanco', 'GHI321D', '1FTYR2CM5MKA12345', '2.2L', 'diesel', 80.00, 23450, 3, 2, '2023-02-01', 'activo', 'demo/unidad.png', 'Unidad de transporte de personal.', 1),
('VEH-005', 'Volkswagen', 'Vento', 'Comfortline', 2019, 'Plata', 'JKL654E', '3VW2B7AJ5JM345678', '1.6L', 'gasolina', 55.00, 12010, 6, 4, '2019-08-12', 'disponible', 'demo/unidad.png', 'Apoyo a trámites de administración.', 1),
('VEH-006', 'Nissan', 'Urvan', 'Panel', 2018, 'Blanco', 'MNO987F', '3N6CM0KN8LK456789', '2.5L', 'gasolina', 65.00, 156430, 9, 2, '2018-04-03', 'en_taller', 'demo/unidad.png', 'En taller externo por clutch.', 1),
('VEH-007', 'Toyota', 'Prius', 'Base', 2024, 'Azul', 'PQR258G', 'JTDKN3DU5A0123456', '1.8L', 'hibrido', 43.00, 8120, 1, 1, '2024-01-20', 'disponible', 'demo/unidad.png', 'Asignada a Dirección General.', 1),
('VEH-008', 'Chevrolet', 'Silverado', 'LT', 2016, 'Negro', 'STU147H', '1GC4YNEY5LF567890', '5.3L', 'gasolina', 98.00, 210400, 8, 4, '2016-11-09', 'fuera_servicio', 'demo/unidad.png', 'Fuera de servicio por falla de motor.', 1);

INSERT INTO vehiculo_fotos (vehiculo_id, ruta, descripcion, es_principal)
SELECT id, 'demo/unidad.png', 'Foto de referencia', 1 FROM vehiculos;

INSERT INTO vehiculo_estado_historial (vehiculo_id, estado_anterior, estado_nuevo, motivo, user_id) VALUES
(2, 'disponible', 'en_comision', 'Salida a comisión COM-2026-001', 2),
(3, 'disponible', 'en_mantenimiento', 'Ingreso a taller por suspensión', 2),
(6, 'activo', 'en_taller', 'Clutch patinando, se envía a taller externo', 2),
(8, 'activo', 'fuera_servicio', 'Falla de motor, en espera de refacciones', 1);

INSERT INTO vehiculo_alerta_config (vehiculo_id, tipo, umbral_verde, umbral_amarillo, umbral_rojo, umbral_verde_dias, umbral_amarillo_dias, umbral_rojo_dias) VALUES
(4, 'cambio_aceite', 10000, 3000, 500, 180, 90, 30),
(8, 'llantas', 30000, 8000, 1000, 730, 365, 90);

INSERT INTO vehiculo_luces_tablero (vehiculo_id, luz_codigo) VALUES
(3, 'check_engine'),
(3, 'frenos'),
(6, 'aceite'),
(8, 'bateria');

INSERT INTO vehiculo_luces_meta (vehiculo_id, origen_tipo, origen_id) VALUES
(3, 'inspeccion', 1),
(6, 'comision', 1),
(8, 'inspeccion', 1);

INSERT INTO herramientas_vehiculo (vehiculo_id, tipo, estado, fecha_vencimiento, observaciones)
SELECT v.id, t.tipo,
    CASE
        WHEN v.id = 2 AND t.tipo = 'extintor' THEN 'vencido'
        WHEN v.id = 2 AND t.tipo = 'linterna' THEN 'danado'
        WHEN v.id = 3 AND t.tipo = 'cruceta' THEN 'ausente'
        WHEN v.id = 6 AND t.tipo = 'botiquin' THEN 'ausente'
        WHEN v.id = 8 AND t.tipo = 'llanta_refaccion' THEN 'danado'
        ELSE 'presente'
    END,
    CASE t.tipo
        WHEN 'extintor' THEN CASE v.id WHEN 2 THEN '2026-10-01' WHEN 6 THEN '2026-12-20' ELSE '2027-08-15' END
        ELSE NULL
    END,
    CASE
        WHEN v.id = 2 AND t.tipo = 'extintor' THEN 'Extintor vencido, programar recarga'
        WHEN v.id = 3 AND t.tipo = 'cruceta' THEN 'No se encontró en la unidad'
        ELSE NULL
    END
FROM vehiculos v
JOIN (
    SELECT 'gato' AS tipo UNION ALL SELECT 'cruceta' UNION ALL SELECT 'extintor' UNION ALL
    SELECT 'botiquin' UNION ALL SELECT 'triangulos' UNION ALL SELECT 'linterna' UNION ALL SELECT 'llanta_refaccion'
) t;

INSERT INTO herramienta_reposiciones (herramienta_id, fecha, estado_anterior, estado_nuevo, observaciones, user_id)
SELECT id, '2026-11-02', 'ausente', 'presente', 'Se repuso el gato después de la comisión a Loreto', 4
FROM herramientas_vehiculo WHERE vehiculo_id = 1 AND tipo = 'gato';

INSERT INTO documentos (
    vehiculo_id, user_id, tipo, titulo, numero_documento, fecha_emision, fecha_vencimiento,
    archivo_ruta, archivo_tipo, uploaded_by
) VALUES
(1, NULL, 'poliza', 'Seguro VEH-001', 'POL-2026-001', '2026-01-15', '2027-01-15', 'demo/documento.pdf', 'application/pdf', 1),
(1, NULL, 'tarjeta_circulacion', 'Tarjeta de circulación VEH-001', 'TC-001-2026', '2026-01-10', '2027-01-10', 'demo/documento.pdf', 'application/pdf', 1),
(1, NULL, 'tenencia', 'Tenencia VEH-001', 'TEN-001-2026', '2026-03-01', '2026-12-31', 'demo/documento.pdf', 'application/pdf', 1),
(2, NULL, 'verificacion', 'Verificación VEH-002', 'VER-002-2026', '2026-06-01', '2026-12-18', 'demo/documento.pdf', 'application/pdf', 2),
(2, NULL, 'poliza', 'Seguro VEH-002', 'POL-2026-002', '2026-02-01', '2026-11-20', 'demo/documento.pdf', 'application/pdf', 2),
(3, NULL, 'factura', 'Factura de adquisición VEH-003', 'FAC-A-003', '2020-01-10', NULL, 'demo/documento.pdf', 'application/pdf', 1),
(4, NULL, 'poliza', 'Seguro VEH-004', 'POL-2026-004', '2026-02-01', '2027-02-01', 'demo/documento.pdf', 'application/pdf', 2),
(4, NULL, 'tarjeta_circulacion', 'Tarjeta de circulación VEH-004', 'TC-004-2026', '2026-02-01', '2026-12-10', 'demo/documento.pdf', 'application/pdf', 2),
(5, NULL, 'verificacion', 'Verificación VEH-005', 'VER-005-2026', '2026-09-01', '2027-03-01', 'demo/documento.pdf', 'application/pdf', 4),
(6, NULL, 'tenencia', 'Tenencia VEH-006', 'TEN-006-2026', '2026-01-20', '2026-12-05', 'demo/documento.pdf', 'application/pdf', 2),
(7, NULL, 'poliza', 'Seguro VEH-007', 'POL-2026-007', '2026-01-20', '2027-01-20', 'demo/documento.pdf', 'application/pdf', 1),
(8, NULL, 'otro', 'Dictamen de baja temporal VEH-008', 'DIC-008', '2026-10-01', '2026-12-31', 'demo/documento.pdf', 'application/pdf', 1),
(NULL, 4, 'licencia', 'Licencia de Juan Pérez López', 'LIC-BCS-44821', '2024-05-01', '2026-12-22', 'demo/documento.pdf', 'application/pdf', 4),
(NULL, 2, 'licencia', 'Licencia de Carlos Mendoza', 'LIC-BCS-22019', '2023-04-12', '2027-04-12', 'demo/documento.pdf', 'application/pdf', 2);

INSERT INTO combustible_cargas (
    vehiculo_id, proveedor_id, tipo_gasolina_id, fecha, litros, importe, kilometraje,
    folio_ticket, factura_ruta, observaciones, rendimiento, costo_por_km, registrado_por
) VALUES
(1, 2, 1, '2026-11-04', 48.50, 1212.50, 44680, 'T-10021', 'demo/documento.pdf', 'Carga en La Paz', 11.20, 2.23, 4),
(1, 2, 1, '2026-11-18', 46.00, 1150.00, 45190, 'T-10088', 'demo/documento.pdf', NULL, 11.09, 2.25, 4),
(2, 2, 2, '2026-11-08', 62.00, 1736.00, 67120, 'T-20014', 'demo/documento.pdf', 'Premium por viaje largo', 9.40, 2.98, 4),
(2, 2, 1, '2026-11-25', 55.00, 1375.00, 67640, 'T-20040', NULL, NULL, 9.45, 2.64, 2),
(3, 3, 1, '2026-10-12', 40.00, 1000.00, 88800, 'T-30007', NULL, 'Antes de ingresar a taller', 12.10, 2.07, 4),
(4, 2, 3, '2026-11-10', 70.00, 1610.00, 22890, 'T-40011', 'demo/documento.pdf', 'Diésel', 13.50, 1.70, 2),
(4, 5, 3, '2026-11-28', 65.00, 1495.00, 23380, 'T-40019', NULL, 'Carga en Cabo San Lucas', 13.27, 1.73, 2),
(5, 2, 1, '2026-11-15', 42.00, 1050.00, 11880, 'T-50003', NULL, NULL, 14.00, 1.79, 4),
(6, 2, 1, '2026-10-30', 58.00, 1450.00, 156100, 'T-60022', NULL, NULL, 8.90, 2.81, 2),
(7, 2, 1, '2026-11-20', 32.00, 800.00, 7900, 'T-70002', 'demo/documento.pdf', 'Rendimiento de híbrido', 18.40, 1.36, 1),
(8, 3, 1, '2026-09-18', 80.00, 2000.00, 210050, 'T-80009', NULL, 'Última carga antes de quedar fuera de servicio', 7.20, 3.47, 4);

INSERT INTO mantenimientos (
    folio, vehiculo_id, tipo, servicio, fecha, kilometraje, es_historico, proveedor_id, descripcion, costo,
    factura_folio, factura_uuid, factura_fecha, factura_subtotal, factura_iva, factura_total,
    factura_ruta, pdf_ruta, responsable_id, autorizado_por, observaciones, estado, created_by
) VALUES
('MNT-2026-001', 1, 'preventivo', 'cambio_aceite', '2026-09-02', 42000, 1, 1, 'Cambio de aceite y filtros', 1450.00,
 'A-1844', 'A1B2C3D4-E5F6-7890-ABCD-EF1234567890', '2026-09-02', 1250.00, 200.00, 1450.00,
 'demo/documento.pdf', 'demo/documento.pdf', 2, 3, 'Servicio en taller de La Paz', 'finalizado', 2),
('MNT-2026-002', 3, 'correctivo', NULL, '2026-11-26', 89120, 0, 1, 'Reparación de suspensión delantera y alineación', 8600.00,
 NULL, NULL, NULL, NULL, NULL, NULL,
 NULL, NULL, 2, 3, 'Unidad sigue en el taller', 'en_proceso', 2),
('MNT-2026-003', 2, 'preventivo', 'llantas', '2026-08-14', 64000, 1, 4, 'Cambio de dos llantas delanteras', 4200.00,
 'LL-552', NULL, '2026-08-14', 3620.69, 579.31, 4200.00,
 'demo/documento.pdf', 'demo/documento.pdf', 2, 3, NULL, 'finalizado', 2),
('MNT-2026-004', 4, 'preventivo', 'afinacion', '2026-12-08', 24000, 0, 5, 'Afinación y revisión de inyectores diésel', 3100.00,
 NULL, NULL, NULL, NULL, NULL, NULL,
 NULL, NULL, 2, NULL, 'Programado, pendiente de autorización', 'programado', 2),
('MNT-2026-005', 6, 'correctivo', NULL, '2026-11-29', 156430, 0, 5, 'Cambio de clutch y baleros', 9800.00,
 NULL, NULL, NULL, NULL, NULL, NULL,
 NULL, NULL, 2, 3, 'Autorizado, en espera de refacción', 'autorizado', 2),
('MNT-2026-006', 8, 'correctivo', NULL, '2026-10-05', 210200, 0, 1, 'Diagnóstico de motor, posible rectificación', 2500.00,
 'DIAG-88', NULL, '2026-10-05', 2155.17, 344.83, 2500.00,
 'demo/documento.pdf', 'demo/documento.pdf', 2, 1, 'Se detuvo la reparación por costo', 'cancelado', 1),
('MNT-2026-007', 5, 'predictivo', NULL, '2026-11-12', 11950, 0, 1, 'Escaneo de fallas y revisión de sensores', 650.00,
 NULL, NULL, NULL, NULL, NULL, NULL,
 NULL, NULL, 4, NULL, NULL, 'pendiente', 4),
('MNT-2026-008', 7, 'preventivo', 'cambio_aceite', '2026-07-01', 5000, 1, 1, 'Primer servicio de agencia', 980.00,
 'AG-100', NULL, '2026-07-01', 844.83, 135.17, 980.00,
 'demo/documento.pdf', 'demo/documento.pdf', 1, 1, NULL, 'finalizado', 1);

INSERT INTO mantenimiento_servicios (mantenimiento_id, servicio, intervalo_km, intervalo_dias) VALUES
(1, 'cambio_aceite', 5000, 365),
(3, 'llantas', 40000, 1095),
(4, 'afinacion', 20000, 730),
(8, 'cambio_aceite', 5000, 365);

INSERT INTO mantenimiento_fotos (mantenimiento_id, ruta) VALUES
(2, 'demo/unidad.png'),
(5, 'demo/unidad.png');

INSERT INTO comisiones (
    folio, vehiculo_id, area_solicitante_id, responsable_id, conductor_nombre, conductor_id,
    responsable_regreso_nombre, responsable_regreso_id, destino, motivo, fecha, hora_salida, hora_regreso,
    km_salida, km_regreso, combustible_salida, combustible_regreso, tanque_adicional,
    tanque_adicional_salida, tanque_adicional_regreso, tanque_adicional_tipo_gasolina_id,
    km_recorridos, litros_consumidos, rendimiento, observaciones, doc_salida_ruta, doc_regreso_ruta,
    estado, created_by
) VALUES
('COM-2026-001', 2, 7, 4, 'Ana Torres Vega', 5, 'Juan Pérez López', 4, 'Cabo San Lucas - reunión de plantel', 'Traslado de documentación y personal del plantel', '2026-12-01', '08:00:00', NULL, 67890, NULL, 75.00, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, 'Comisión en curso', 'demo/documento.pdf', NULL, 'en_curso', 4),
('COM-2026-002', 1, 5, 4, 'Juan Pérez López', 4, 'Juan Pérez López', 4, 'Todos Santos', 'Entrega de oficios a la coordinación regional', '2026-11-20', '09:00:00', '16:40:00', 44820, 45110, 90.00, 55.00, 0, NULL, NULL, NULL, 290, 28.00, 10.36, 'Sin incidentes', 'demo/documento.pdf', 'demo/documento.pdf', 'finalizada', 4),
('COM-2026-003', 5, 6, 4, 'Lic. Patricia Morales Cruz', 3, NULL, NULL, 'Oficinas centrales', 'Recoger cheques y vales', '2026-12-03', '10:30:00', NULL, 12010, NULL, 60.00, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, 'Borrador pendiente de salida', NULL, NULL, 'borrador', 5),
('COM-2026-004', 4, 3, 2, 'Carlos Mendoza Ruiz', 6, 'Ing. Roberto Sánchez Díaz', 2, 'Loreto', 'Traslado de equipo de mantenimiento', '2026-11-12', '06:30:00', '19:10:00', 22100, 22840, 80.00, 35.00, 1, 100.00, 40.00, 3, 740, 62.00, 11.94, 'Se usó tanque adicional de diésel', 'demo/documento.pdf', 'demo/documento.pdf', 'finalizada', 2),
('COM-2026-005', 7, 1, 1, 'Lic. Patricia Morales Cruz', 3, 'Administrador General', 1, 'Aeropuerto de La Paz', 'Recoger visita de oficinas centrales', '2026-11-05', '11:00:00', NULL, 7600, NULL, 50.00, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, 'La visita se canceló', NULL, NULL, 'cancelada', 1),
('COM-2026-006', 6, 9, 2, 'Sofía Ramírez Castro', 7, 'Carlos Mendoza Ruiz', 2, 'Ciudad Constitución', 'Apoyo a inventario de almacén', '2026-10-22', '07:15:00', '18:05:00', 155200, 155980, 70.00, 25.00, 0, NULL, NULL, NULL, 780, 58.00, 13.45, NULL, 'demo/documento.pdf', 'demo/documento.pdf', 'finalizada', 2);

INSERT INTO comision_herramientas (comision_id, momento, tipo) VALUES
(1, 'salida', 'gato'), (1, 'salida', 'cruceta'), (1, 'salida', 'extintor'), (1, 'salida', 'botiquin'), (1, 'salida', 'triangulos'), (1, 'salida', 'linterna'), (1, 'salida', 'llanta_refaccion'),
(2, 'salida', 'gato'), (2, 'salida', 'extintor'), (2, 'salida', 'botiquin'), (2, 'salida', 'triangulos'), (2, 'salida', 'llanta_refaccion'),
(2, 'regreso', 'gato'), (2, 'regreso', 'extintor'), (2, 'regreso', 'botiquin'), (2, 'regreso', 'triangulos'), (2, 'regreso', 'llanta_refaccion'),
(4, 'salida', 'gato'), (4, 'salida', 'extintor'), (4, 'salida', 'triangulos'), (4, 'salida', 'llanta_refaccion'),
(4, 'regreso', 'gato'), (4, 'regreso', 'extintor'), (4, 'regreso', 'triangulos'), (4, 'regreso', 'llanta_refaccion');

INSERT INTO comision_luces_tablero (comision_id, momento, luz_codigo) VALUES
(1, 'salida', 'combustible'),
(4, 'salida', 'precalentamiento'),
(6, 'regreso', 'aceite');

INSERT INTO comision_niveles_liquidos (comision_id, momento, liquido_codigo, nivel) VALUES
(1, 'salida', 'aceite_motor', 'lleno'),
(1, 'salida', 'liquido_frenos', 'lleno'),
(1, 'salida', 'refrigerante', 'medio'),
(1, 'salida', 'direccion_hidraulica', 'lleno'),
(1, 'salida', 'limpiaparabrisas', 'bajo'),
(1, 'salida', 'transmision', 'lleno'),
(2, 'salida', 'aceite_motor', 'lleno'),
(2, 'salida', 'liquido_frenos', 'lleno'),
(2, 'salida', 'refrigerante', 'lleno'),
(2, 'salida', 'direccion_hidraulica', 'medio'),
(2, 'salida', 'limpiaparabrisas', 'lleno'),
(2, 'salida', 'transmision', 'lleno'),
(2, 'regreso', 'aceite_motor', 'lleno'),
(2, 'regreso', 'liquido_frenos', 'lleno'),
(2, 'regreso', 'refrigerante', 'lleno'),
(2, 'regreso', 'direccion_hidraulica', 'medio'),
(2, 'regreso', 'limpiaparabrisas', 'medio'),
(2, 'regreso', 'transmision', 'lleno'),
(4, 'salida', 'aceite_motor', 'lleno'),
(4, 'salida', 'liquido_frenos', 'medio'),
(4, 'salida', 'refrigerante', 'lleno'),
(4, 'salida', 'direccion_hidraulica', 'lleno'),
(4, 'salida', 'limpiaparabrisas', 'lleno'),
(4, 'salida', 'transmision', 'medio'),
(4, 'regreso', 'aceite_motor', 'lleno'),
(4, 'regreso', 'liquido_frenos', 'medio'),
(4, 'regreso', 'refrigerante', 'medio'),
(4, 'regreso', 'direccion_hidraulica', 'lleno'),
(4, 'regreso', 'limpiaparabrisas', 'lleno'),
(4, 'regreso', 'transmision', 'medio');

INSERT INTO comision_fotos (comision_id, ruta, tipo) VALUES
(1, 'demo/unidad.png', 'salida'),
(2, 'demo/unidad.png', 'salida'),
(2, 'demo/unidad.png', 'regreso'),
(4, 'demo/unidad.png', 'otro');

INSERT INTO inspecciones (
    folio, vehiculo_id, responsable_id, realizado_por, kilometraje, es_historico, nivel_combustible,
    fecha, observaciones_generales, resultado_general
) VALUES
('INS-2026-0001', 1, 4, 'Juan Pérez López', 45190, 0, 70.00, '2026-11-18', 'Unidad en buen estado general', 'aprobada'),
('INS-2026-0002', 3, 2, 'Carlos Mendoza Ruiz', 89120, 0, 40.00, '2026-11-25', 'Luz de motor y frenos encendidas. Se canaliza a taller.', 'rechazada'),
('INS-2026-0003', 4, 2, 'Ing. Roberto Sánchez Díaz', 22890, 0, 85.00, '2026-11-10', 'Llantas con desgaste parejo. Extintor vigente.', 'aprobada'),
('INS-2026-0004', 5, 4, 'Juan Pérez López', 11000, 1, 55.00, '2026-06-02', 'Inspección histórica previa al registro en el sistema', 'condicionada'),
('INS-2026-0005', 7, 1, 'Administrador General', 7900, 0, 60.00, '2026-11-20', 'Sin observaciones', 'aprobada'),
('INS-2026-0006', 8, 4, 'Juan Pérez López', 210200, 0, 15.00, '2026-10-04', 'Batería débil y fuga de aceite', 'rechazada');

INSERT INTO inspeccion_items (inspeccion_id, item_codigo, item_nombre, calificacion, observaciones)
SELECT i.id, x.codigo, x.nombre,
    CASE
        WHEN i.id = 2 AND x.codigo IN ('frenos', 'suspension') THEN 'malo'
        WHEN i.id = 4 AND x.codigo = 'llantas' THEN 'regular'
        WHEN i.id = 6 AND x.codigo IN ('aceite', 'bateria') THEN 'malo'
        WHEN i.id = 6 AND x.codigo = 'llantas' THEN 'regular'
        ELSE 'bueno'
    END,
    CASE
        WHEN i.id = 2 AND x.codigo = 'frenos' THEN 'Pedal esponjoso'
        WHEN i.id = 6 AND x.codigo = 'aceite' THEN 'Nivel bajo y consumo alto'
        ELSE NULL
    END
FROM inspecciones i
JOIN (
    SELECT 'aceite' codigo, 'Aceite' nombre UNION ALL
    SELECT 'anticongelante', 'Anticongelante' UNION ALL
    SELECT 'frenos', 'Frenos' UNION ALL
    SELECT 'direccion_hidraulica', 'Dirección hidráulica' UNION ALL
    SELECT 'bateria', 'Batería' UNION ALL
    SELECT 'luces', 'Luces' UNION ALL
    SELECT 'direccionales', 'Direccionales' UNION ALL
    SELECT 'llantas', 'Llantas' UNION ALL
    SELECT 'suspension', 'Suspensión' UNION ALL
    SELECT 'herramientas', 'Herramientas' UNION ALL
    SELECT 'equipo_emergencia', 'Equipo de emergencia'
) x;

INSERT INTO inspeccion_luces_tablero (inspeccion_id, luz_codigo) VALUES
(2, 'check_engine'),
(2, 'frenos'),
(6, 'bateria'),
(6, 'aceite');

INSERT INTO inspeccion_fotos (inspeccion_id, item_codigo, ruta) VALUES
(2, 'frenos', 'demo/unidad.png'),
(6, 'aceite', 'demo/unidad.png');

INSERT INTO danios (vehiculo_id, tipo_dano, ubicacion, descripcion, estado, reportado_por, mantenimiento_id) VALUES
(3, 'golpe', 'Defensa delantera izquierda', 'Golpe contra un tope en el estacionamiento del plantel', 'en_reparacion', 4, 2),
(2, 'rayon', 'Puerta trasera derecha', 'Rayón de unos 15 cm, sin abolladura', 'en_evaluacion', 4, NULL),
(1, 'llanta', 'Llanta trasera izquierda', 'Ponchadura reparada en ruta', 'reparado', 4, NULL),
(6, 'interior', 'Asiento del conductor', 'Tapicería rasgada', 'reportado', 2, NULL),
(8, 'faro', 'Faro derecho', 'Mica estrellada', 'cerrado_sin_accion', 4, 6),
(5, 'cristal', 'Parabrisas', 'Estrella pequeña del lado del copiloto', 'reportado', 5, NULL);

INSERT INTO danio_seguimiento (danio_id, estado_anterior, estado_nuevo, comentario, user_id) VALUES
(1, 'reportado', 'en_evaluacion', 'Se cotizó con el taller del Pacífico', 2),
(1, 'en_evaluacion', 'en_reparacion', 'Se incluye en la orden de suspensión', 3),
(3, 'reportado', 'reparado', 'Se parchó en sitio, sin costo de taller', 4),
(5, 'reportado', 'cerrado_sin_accion', 'La unidad quedó fuera de servicio; el faro se atenderá con el motor', 1);

INSERT INTO danio_fotos (danio_id, ruta) VALUES
(1, 'demo/unidad.png'),
(2, 'demo/unidad.png'),
(5, 'demo/unidad.png');

INSERT INTO alertas (vehiculo_id, documento_id, tipo, titulo, mensaje, nivel, atendida, atendida_por, atendida_en, comentario_atencion) VALUES
(2, 5, 'seguro', 'Seguro vencido VEH-002', 'La póliza POL-2026-002 venció el 20 de noviembre de 2026', 'rojo', 0, NULL, NULL, NULL),
(2, 4, 'verificacion', 'Verificación por vencer VEH-002', 'La verificación vence el 18 de diciembre de 2026', 'amarillo', 0, NULL, NULL, NULL),
(4, 8, 'tarjeta_circulacion', 'Tarjeta por vencer VEH-004', 'La tarjeta de circulación vence el 10 de diciembre de 2026', 'amarillo', 0, NULL, NULL, NULL),
(6, 10, 'tenencia', 'Tenencia por vencer VEH-006', 'La tenencia vence el 5 de diciembre de 2026', 'amarillo', 0, NULL, NULL, NULL),
(NULL, 13, 'licencia', 'Licencia por vencer', 'La licencia de Juan Pérez López vence el 22 de diciembre de 2026', 'amarillo', 0, NULL, NULL, NULL),
(3, NULL, 'cambio_aceite', 'Cambio de aceite pendiente VEH-003', 'La unidad está en taller y el servicio de aceite está vencido por kilometraje', 'rojo', 0, NULL, NULL, NULL),
(8, NULL, 'llantas', 'Llantas VEH-008', 'La unidad fuera de servicio requiere revisión de llantas', 'rojo', 1, 2, '2026-10-06 09:30:00', 'Se atenderá cuando regrese a servicio'),
(1, 1, 'seguro', 'Seguro vigente VEH-001', 'La póliza está vigente hasta enero de 2027', 'verde', 1, 1, '2026-11-01 12:00:00', 'Sin acción'),
(7, NULL, 'bateria', 'Batería VEH-007', 'Revisión preventiva de batería del híbrido dentro del plazo', 'verde', 0, NULL, NULL, NULL),
(5, NULL, 'afinacion', 'Afinación VEH-005', 'Aún falta kilometraje para la afinación', 'verde', 0, NULL, NULL, NULL);

INSERT INTO auditoria (user_id, accion, tabla_afectada, registro_id, valores_anteriores, valores_nuevos, ip_address, user_agent) VALUES
(1, 'insert', 'vehiculos', 1, NULL, JSON_OBJECT('numero_economico', 'VEH-001', 'estado', 'disponible'), '127.0.0.1', 'carga-demo'),
(2, 'update', 'vehiculos', 2, JSON_OBJECT('estado', 'disponible'), JSON_OBJECT('estado', 'en_comision'), '127.0.0.1', 'carga-demo'),
(4, 'insert', 'comisiones', 1, NULL, JSON_OBJECT('folio', 'COM-2026-001', 'estado', 'en_curso'), '127.0.0.1', 'carga-demo'),
(2, 'insert', 'mantenimientos', 2, NULL, JSON_OBJECT('folio', 'MNT-2026-002', 'estado', 'en_proceso'), '127.0.0.1', 'carga-demo'),
(3, 'update', 'danios', 1, JSON_OBJECT('estado', 'en_evaluacion'), JSON_OBJECT('estado', 'en_reparacion'), '127.0.0.1', 'carga-demo');

INSERT INTO access_logs (user_id, email_intentado, exito, motivo, ip_address, user_agent) VALUES
(1, 'admin@cecytebcs.edu.mx', 1, NULL, '127.0.0.1', 'carga-demo'),
(2, 'transporte@cecytebcs.edu.mx', 1, NULL, '192.168.1.162', 'carga-demo'),
(4, 'responsable@cecytebcs.edu.mx', 1, NULL, '192.168.1.50', 'carga-demo'),
(NULL, 'consulta@cecytebcs.edu.mx', 0, 'password_incorrecto', '192.168.1.50', 'carga-demo');

UPDATE comisiones SET
    observaciones_salida = 'Unidad entregada sin daños visibles.',
    observaciones_regreso = NULL
WHERE folio = 'COM-2026-001';

UPDATE comisiones SET
    observaciones_salida = 'Salida con documentos completos y extintor vigente.',
    observaciones_regreso = 'Regresó sin incidentes. Combustible a la mitad.'
WHERE folio = 'COM-2026-002';
