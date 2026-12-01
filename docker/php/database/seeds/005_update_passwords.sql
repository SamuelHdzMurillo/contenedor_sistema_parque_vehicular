-- Actualiza contraseñas de usuarios predeterminados (ver usuarios_predeterminados.txt)
USE sicv_cecyte_bcs;

UPDATE users SET password_hash = '$2y$10$./JtRbB1LVONooAs3E/TfO0fh6pGZehxeqCAGvHhgFe5imVLC4UQK' WHERE email = 'admin@cecytebcs.edu.mx';
UPDATE users SET password_hash = '$2y$10$QKmb3LuHiyQrj.tKnE4dFupOBO/Y.o.t17ksjynBksztdvl88f4wy' WHERE email = 'transporte@cecytebcs.edu.mx';
UPDATE users SET password_hash = '$2y$10$oymIVg7TljXAU3j4OyGGl.Jbz.V9TKwA7HUz4EBSND9gsf6CT5t/C' WHERE email = 'supervisor@cecytebcs.edu.mx';
UPDATE users SET password_hash = '$2y$10$32Rn4CId9BbT9uPJkX4ClObKqJRLnNiBWPJDIEDH6k2chtiZXm/ta' WHERE email = 'responsable@cecytebcs.edu.mx';
UPDATE users SET password_hash = '$2y$10$SMHL7hjPzZBKp3raOvIx3OpAEOUFGzUpOPUdM/M69TGOMWitG80Ka' WHERE email = 'consulta@cecytebcs.edu.mx';
