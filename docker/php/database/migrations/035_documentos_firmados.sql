-- PDF firmado de mantenimiento, daños y combustible.
ALTER TABLE mantenimientos
    ADD COLUMN documento_ruta VARCHAR(255) NULL AFTER pdf_ruta;

ALTER TABLE danios
    ADD COLUMN documento_ruta VARCHAR(255) NULL AFTER descripcion;

ALTER TABLE combustible_cargas
    ADD COLUMN documento_ruta VARCHAR(255) NULL AFTER factura_ruta;
