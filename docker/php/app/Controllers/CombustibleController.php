<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Request;
use App\Services\CombustibleService;
use RuntimeException;

final class CombustibleController extends BaseController
{
    public function __construct(
        private readonly CombustibleService $combustible = new CombustibleService()
    ) {
    }

    public function index(Request $request): never
    {
        $page = max(1, (int) $request->input('page', 1));
        $vehiculoId = $request->input('vehiculo_id');
        $result = $this->combustible->paginate(
            $page,
            (is_string($vehiculoId) && ctype_digit($vehiculoId)) ? (int) $vehiculoId : null,
            filtro_texto($request->input('q')),
            filtro_anio($request->input('anio'))
        );
        $this->render('combustible.index', array_merge($result, $this->combustible->getFormData()));
    }

    public function create(Request $request): never
    {
        discard_old_if_vehiculo_mismatch();
        $vehiculoId = $request->input('vehiculo_id');
        $this->render('combustible.create', $this->combustible->getFormData(
            is_numeric($vehiculoId) ? (int) $vehiculoId : null
        ));
    }

    public function store(Request $request): never
    {
        $this->validateCsrf($request);
        $userId = auth_id();
        if ($userId === null) {
            $this->redirect('login');
        }

        try {
            $data = $request->post();
            $data['archivo_ticket'] = $request->file('archivo_ticket');
            $this->combustible->create($data, $userId);
            clear_old();
            flash('success', 'Carga de combustible registrada correctamente.');
            $this->redirect('combustible');
        } catch (RuntimeException $e) {
            flash_old($request->post());
            flash('error', $e->getMessage());
            $this->redirect('combustible/create');
        }
    }

    public function cargarDocumento(Request $request, string $id): never
    {
        $this->validateCsrf($request);
        $error = $this->combustible->cargarDocumento((int) $id, $request->file('archivo'));
        flash($error ? 'error' : 'success', $error ?? 'Documento firmado guardado correctamente.');
        $this->redirect('combustible/' . $id . '/edit#documento');
    }

    public function edit(Request $request, string $id): never
    {
        $data = $this->combustible->getFormDataForEdit((int) $id);
        if ($data === null) {
            flash('error', 'Carga de combustible no encontrada.');
            $this->redirect('combustible');
        }
        $this->render('combustible.edit', $data);
    }

    public function update(Request $request, string $id): never
    {
        $this->validateCsrf($request);
        if (auth_id() === null) {
            $this->redirect('login');
        }

        $data = $request->all();
        $data['archivo_ticket'] = $request->file('archivo_ticket');
        $error = $this->combustible->update((int) $id, $data);
        if ($error !== null) {
            flash_old($request->all());
            flash('error', $error);
            $this->redirect('combustible/' . $id . '/edit');
        }
        flash('success', 'Carga de combustible actualizada correctamente.');
        $this->redirect('combustible');
    }

    public function eliminar(Request $request, string $id): never
    {
        $this->validateCsrf($request);
        $error = $this->combustible->eliminar((int) $id);
        flash($error ? 'error' : 'success', $error ?? 'Carga de combustible eliminada correctamente.');
        $this->redirect('combustible');
    }
}
