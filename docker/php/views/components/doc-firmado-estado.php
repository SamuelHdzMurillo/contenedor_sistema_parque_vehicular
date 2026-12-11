<?php
$items = $items ?? [];
?>
<div class="doc-firmado-estado">
    <?php foreach ($items as $item): ?>
    <?php $cargado = !empty($item['cargado']); ?>
    <span class="badge <?= $cargado ? 'badge-success' : 'badge-warning' ?>" title="<?= e((string) ($item['label'] ?? 'Documento')) ?>">
        <?= e((string) ($item['label'] ?? 'Documento')) ?>: <?= $cargado ? 'cargado' : 'pendiente' ?>
    </span>
    <?php endforeach; ?>
</div>
