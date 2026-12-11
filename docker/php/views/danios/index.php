<?php $pageTitle = 'Daños'; $data = $data ?? []; ?>
<div class="page-header">
    <div>
        <h1 class="page-title">Reporte de daños</h1>
        <p class="page-subtitle">Incidencias y seguimiento de reparaciones</p>
    </div>
    <?php if (can('danios.create')): ?>
    <div class="page-actions"><a href="<?= url('danios/create') ?>" class="btn btn-primary">+ Reportar daño</a></div>
    <?php endif; ?>
</div>
<div class="card">
    <form class="filters-bar" method="get">
        <?php App\Core\View::component('filtro-buscar-anio', [
            'anios' => $anios ?? [],
            'placeholder' => 'Vehículo, tipo, ubicación o descripción…',
        ]); ?>
        <div class="form-group">
            <label class="form-label" for="estado">Estado</label>
            <select id="estado" name="estado" class="form-select">
                <option value="">Todos</option>
                <?php foreach (['reportado','en_evaluacion','en_reparacion','reparado','cerrado_sin_accion'] as $est): ?>
                <option value="<?= e($est) ?>" <?= ($_GET['estado'] ?? '') === $est ? 'selected' : '' ?>><?= e(ucfirst(str_replace('_', ' ', $est))) ?></option>
                <?php endforeach; ?>
            </select>
        </div>
        <button type="submit" class="btn btn-info">Filtrar</button>
        <?php if (($_GET['q'] ?? '') !== '' || ($_GET['anio'] ?? '') !== '' || ($_GET['estado'] ?? '') !== ''): ?>
        <a href="<?= url('danios') ?>" class="btn btn-secondary">Limpiar</a>
        <?php endif; ?>
    </form>
    <div class="table-responsive">
        <table class="table">
            <thead><tr><th>Fecha</th><th>Vehículo</th><th>Tipo</th><th>Ubicación</th><th>Estado</th><th>Firmado</th><th></th></tr></thead>
            <tbody>
                <?php if (empty($data)): ?>
                <tr><td colspan="7" class="text-center text-muted">Sin registros</td></tr>
                <?php else: foreach ($data as $d): ?>
                <tr>
                    <td><?= format_datetime($d['created_at']) ?></td>
                    <td><?= e($d['numero_economico'] ?? '—') ?></td>
                    <td><?= e($d['tipo_dano']) ?></td>
                    <td><?= e($d['ubicacion']) ?></td>
                    <td><span class="badge badge-warning"><?= e(str_replace('_', ' ', $d['estado'])) ?></span></td>
                    <td><?php App\Core\View::component('doc-firmado-estado', ['items' => [
                        ['label' => 'Daño', 'cargado' => !empty($d['documento_ruta'])],
                    ]]); ?></td>
                    <td class="table-actions">
                        <a href="<?= url('danios/' . $d['id']) ?>" class="btn btn-sm btn-info">Ver</a>
                        <?php if (can('danios.update')): ?>
                        <a href="<?= url('danios/' . $d['id'] . '/edit') ?>" class="btn btn-sm btn-secondary">Editar</a>
                        <form action="<?= url('danios/' . $d['id'] . '/eliminar') ?>" method="post" class="inline-form">
                            <?= csrf_field() ?>
                            <button type="submit" class="btn btn-sm btn-danger" data-confirm="¿Confirma eliminar este reporte de daño? Esta acción no se puede deshacer.">Eliminar</button>
                        </form>
                        <?php endif; ?>
                    </td>
                </tr>
                <?php endforeach; endif; ?>
            </tbody>
        </table>
    </div>
    <?php App\Core\View::component('pagination', ['page' => $page ?? 1, 'total' => $total ?? 0, 'per_page' => $per_page ?? 15]); ?>
</div>
