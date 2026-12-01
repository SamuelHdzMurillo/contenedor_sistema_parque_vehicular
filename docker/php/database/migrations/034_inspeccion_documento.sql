-- PDF firmado de la inspección, igual que los documentos firmados de comisión.
ALTER TABLE inspecciones
    ADD COLUMN documento_ruta VARCHAR(255) NULL AFTER firma_digital;
