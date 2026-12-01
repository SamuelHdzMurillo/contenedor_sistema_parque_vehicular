-- Usuario predeterminado por cada rol (contraseñas en usuarios_predeterminados.txt)
USE sicv_cecyte_bcs;

INSERT INTO users (role_id, area_id, nombre, apellido_paterno, apellido_materno, email, telefono, password_hash, activo) VALUES
(1, NULL, 'Administrador', 'General', 'SICV', 'admin@cecytebcs.edu.mx', NULL, '$2y$10$./JtRbB1LVONooAs3E/TfO0fh6pGZehxeqCAGvHhgFe5imVLC4UQK', 1),
(2, NULL, 'Administrador', 'Transporte', 'SICV', 'transporte@cecytebcs.edu.mx', NULL, '$2y$10$QKmb3LuHiyQrj.tKnE4dFupOBO/Y.o.t17ksjynBksztdvl88f4wy', 1),
(3, NULL, 'Usuario', 'Supervisor', 'SICV', 'supervisor@cecytebcs.edu.mx', NULL, '$2y$10$oymIVg7TljXAU3j4OyGGl.Jbz.V9TKwA7HUz4EBSND9gsf6CT5t/C', 1),
(4, NULL, 'Responsable', 'Vehiculo', 'SICV', 'responsable@cecytebcs.edu.mx', NULL, '$2y$10$32Rn4CId9BbT9uPJkX4ClObKqJRLnNiBWPJDIEDH6k2chtiZXm/ta', 1),
(5, NULL, 'Usuario', 'Consulta', 'SICV', 'consulta@cecytebcs.edu.mx', NULL, '$2y$10$SMHL7hjPzZBKp3raOvIx3OpAEOUFGzUpOPUdM/M69TGOMWitG80Ka', 1);
