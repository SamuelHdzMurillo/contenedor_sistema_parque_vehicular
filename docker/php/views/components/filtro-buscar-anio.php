<?php
$anios = $anios ?? [];
$placeholder = $placeholder ?? 'Folio, vehículo…';
$qId = $q_id ?? 'q';
$anioId = $anio_id ?? 'anio';
$qValue = (string) ($_GET['q'] ?? '');
$anioValue = (string) ($_GET['anio'] ?? '');
?>
<div class="form-group">
    <label class="form-label" for="<?= e($qId) ?>">Buscar</label>
    <input type="search" id="<?= e($qId) ?>" name="q" class="form-control" placeholder="<?= e($placeholder) ?>" value="<?= e($qValue) ?>">
</div>
<div class="form-group">
    <label class="form-label" for="<?= e($anioId) ?>">Año</label>
    <select id="<?= e($anioId) ?>" name="anio" class="form-select">
        <option value="">Todos</option>
        <?php foreach ($anios as $anio): ?>
        <option value="<?= (int) $anio ?>" <?= $anioValue === (string) $anio ? 'selected' : '' ?>><?= (int) $anio ?></option>
        <?php endforeach; ?>
    </select>
</div>
