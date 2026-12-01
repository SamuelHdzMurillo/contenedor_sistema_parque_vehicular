-- Observaciones de salida y de regreso, aparte de las observaciones de la comisión.
ALTER TABLE comisiones
    ADD COLUMN observaciones_salida TEXT NULL AFTER observaciones,
    ADD COLUMN observaciones_regreso TEXT NULL AFTER observaciones_salida;
