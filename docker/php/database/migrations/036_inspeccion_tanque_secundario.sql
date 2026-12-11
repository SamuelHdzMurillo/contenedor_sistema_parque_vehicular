-- Tanque secundario en la inspección: si lo trae, se guarda el nivel.
ALTER TABLE inspecciones
    ADD COLUMN tanque_secundario TINYINT(1) NOT NULL DEFAULT 0 AFTER nivel_combustible,
    ADD COLUMN tanque_secundario_nivel DECIMAL(5,2) NULL AFTER tanque_secundario;
