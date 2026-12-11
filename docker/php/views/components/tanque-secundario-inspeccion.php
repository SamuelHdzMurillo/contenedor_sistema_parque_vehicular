<?php
$tiene = (int) old('tanque_secundario', $tieneTanque ?? 0) === 1;
$nivel = old_nonempty('tanque_secundario_nivel', $nivelTanque ?? ($tiene ? 100 : null));
?>
<div class="form-group tanque-adicional-block mb-0" data-tanque-adicional<?= $tiene ? ' data-tanque-adicional-active' : '' ?>>
    <label class="form-label">¿Tiene tanque secundario?</label>
    <div class="rating-group mb-2">
        <label class="rating-bueno">
            <input type="radio" name="tanque_secundario" value="0" data-tanque-adicional-toggle <?= !$tiene ? 'checked' : '' ?>>
            <span>No</span>
        </label>
        <label class="rating-regular">
            <input type="radio" name="tanque_secundario" value="1" data-tanque-adicional-toggle <?= $tiene ? 'checked' : '' ?>>
            <span>Sí</span>
        </label>
    </div>
    <div data-tanque-adicional-salida<?= $tiene ? '' : ' hidden' ?>>
        <?php App\Core\View::component('combustible-fraccion-select', [
            'id' => 'tanque_secundario_nivel',
            'name' => 'tanque_secundario_nivel',
            'label' => '¿Cuánto tiene el tanque secundario?',
            'valuePorcentaje' => $nivel,
            'required' => $tiene,
        ]); ?>
    </div>
</div>
