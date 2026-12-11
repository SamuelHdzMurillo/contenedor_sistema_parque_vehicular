<?php
$titulo = $titulo ?? 'Documento firmado';
$descripcion = $descripcion ?? 'Imprima el formato, fírmelo y guarde aquí el PDF.';
$cargado = !empty($cargado);
$formatoUrl = $formato_url ?? '';
$archivoUrl = $archivo_url ?? '';
$action = $action ?? '';
$puedeSubir = !empty($puede_subir);
?>
<div class="card mb-2" id="documento">
    <div class="card-header">
        <h3><?= e($titulo) ?></h3>
        <p class="card-header-hint"><?= e($descripcion) ?></p>
    </div>
    <div class="card-body">
        <div class="comision-doc-panel">
            <div class="comision-doc-panel-head">
                <h3><?= e($titulo) ?></h3>
                <span class="badge <?= $cargado ? 'badge-success' : 'badge-warning' ?>"><?= $cargado ? 'Cargado' : 'Pendiente' ?></span>
            </div>
            <div class="comision-doc-panel-body">
                <div class="comision-doc-status<?= $cargado ? ' is-loaded' : '' ?>">
                    <div class="comision-doc-status-icon">PDF</div>
                    <div class="comision-doc-status-text">
                        <?php if ($cargado): ?>
                        <strong>Documento firmado disponible</strong>
                        <span>El PDF ya está registrado como evidencia.</span>
                        <?php else: ?>
                        <strong>Sin documento firmado</strong>
                        <span>Descargue el formato, fírmelo y súbalo en PDF.</span>
                        <?php endif; ?>
                    </div>
                </div>
                <div class="comision-doc-actions">
                    <?php if ($formatoUrl !== ''): ?>
                    <a href="<?= e($formatoUrl) ?>" class="btn btn-sm btn-secondary" target="_blank">Descargar formato</a>
                    <?php endif; ?>
                    <?php if ($cargado && $archivoUrl !== ''): ?>
                    <a href="<?= e($archivoUrl) ?>" target="_blank" class="btn btn-sm btn-secondary">Ver PDF firmado</a>
                    <?php endif; ?>
                </div>
                <?php if ($puedeSubir && $action !== ''): ?>
                <form action="<?= e($action) ?>" method="post" enctype="multipart/form-data" class="comision-doc-upload">
                    <?= csrf_field() ?>
                    <span class="comision-doc-upload-label"><?= $cargado ? 'Reemplazar archivo' : 'Guardar PDF firmado' ?></span>
                    <input type="file" name="archivo" class="form-control" accept="application/pdf" required>
                    <div class="comision-doc-upload-actions">
                        <button type="submit" class="btn btn-sm btn-primary"><?= $cargado ? 'Reemplazar documento' : 'Guardar documento' ?></button>
                    </div>
                </form>
                <?php endif; ?>
            </div>
        </div>
    </div>
</div>
