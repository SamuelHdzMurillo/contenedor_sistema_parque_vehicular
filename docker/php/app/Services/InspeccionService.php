<?php

declare(strict_types=1);

namespace App\Services;

use App\Helpers\FileUploader;
use App\Repositories\AlertaRepository;
use App\Repositories\CatalogoRepository;
use App\Repositories\DanioRepository;
use App\Repositories\InspeccionRepository;
use App\Repositories\VehiculoRepository;

final class InspeccionService
{
    public function __construct(
        private readonly InspeccionRepository $repo = new InspeccionRepository(),
        private readonly VehiculoRepository $vehiculos = new VehiculoRepository(),
        private readonly AlertaRepository $alertas = new AlertaRepository(),
        private readonly CatalogoRepository $catalogos = new CatalogoRepository(),
        private readonly DanioRepository $danios = new DanioRepository(),
    ) {
    }

    public function paginate(int $page = 1, ?string $search = null, ?int $anio = null): array
    {
        $filters = array_filter([
            'search' => $search,
            'anio' => $anio,
        ], static fn (mixed $value): bool => $value !== null && $value !== '');
        $result = $this->repo->paginate($page, 15, $filters);
        $result['anios'] = $this->repo->aniosDisponibles();

        return $result;
    }

    public function getFormData(): array
    {
        return [
            'vehiculos' => $this->catalogos->getVehiculosOperativos(),
            'items' => InspeccionRepository::INSPECCION_ITEMS,
            'luces_tablero' => InspeccionRepository::LUCES_TABLERO,
            'responsables' => $this->catalogos->getUsersForSelect(),
            'areas' => $this->catalogos->getAreas(),
        ];
    }

    public function getFormDataForCreate(?int $vehiculoId = null): array
    {
        $data = $this->getFormData();
        if ($vehiculoId !== null && $vehiculoId > 0) {
            $data['vehiculo_luces_preset'] = $this->vehiculos->getLucesTablero($vehiculoId);
        }

        return $data;
    }

    public function getFormDataForEdit(int $id): ?array
    {
        $inspeccion = $this->repo->findWithItems($id);
        if ($inspeccion === null) {
            return null;
        }

        return array_merge($this->getFormData(), ['inspeccion' => $inspeccion]);
    }

    public function find(int $id): ?array
    {
        $data = $this->repo->findWithItems($id);
        if ($data === null) {
            return null;
        }
        $hasta = (string) ($data['created_at'] ?? ($data['fecha'] . ' 23:59:59'));
        $daniosAbiertos = $this->danios->getAbiertosPorVehiculo((int) $data['vehiculo_id'], $hasta);

        return ['inspeccion' => $data, 'danios_abiertos' => $daniosAbiertos];
    }

    public function cargarDocumento(int $id, ?array $file): ?string
    {
        $inspeccion = $this->repo->findById($id);
        if ($inspeccion === null) {
            return 'Inspección no encontrada.';
        }
        if ($file === null) {
            return 'Debe seleccionar el PDF firmado.';
        }

        try {
            $ruta = FileUploader::uploadDocument($file, 'inspecciones/documentos');
            if ($ruta === null) {
                return 'No se pudo guardar el documento.';
            }

            $anterior = trim((string) ($inspeccion['documento_ruta'] ?? ''));
            if (!$this->repo->updateDocumento($id, $ruta)) {
                $this->borrarArchivo($ruta);
                return 'No se pudo registrar el documento en la inspección.';
            }
            if ($anterior !== '' && $anterior !== $ruta) {
                $this->borrarArchivo($anterior);
            }

            AuditService::log('UPDATE', 'inspecciones', $id, null, ['documento_ruta' => $ruta]);
            return null;
        } catch (\Throwable $e) {
            return user_facing_error($e, 'No se pudo guardar el documento firmado.');
        }
    }

    public function eliminar(int $id): ?string
    {
        try {
            $inspeccion = $this->repo->findWithItems($id);
            if ($inspeccion === null) {
                return 'Inspección no encontrada.';
            }

            $this->repo->beginTransaction();

            $this->vehiculos->clearLucesTableroIfOrigin(
                (int) $inspeccion['vehiculo_id'],
                'inspeccion',
                $id
            );

            $this->eliminarArchivosInspeccion($inspeccion);

            if (!$this->repo->delete($id)) {
                throw new \RuntimeException('No se pudo eliminar la inspección.');
            }

            $this->repo->commit();
            AuditService::log('DELETE', 'inspecciones', $id, $inspeccion, null);
            return null;
        } catch (\Throwable $e) {
            $this->repo->rollBack();
            return user_facing_error($e, 'No se pudo eliminar la inspección.');
        }
    }

    public function create(array $data, int $userId): int
    {
        $data = $this->normalizeHistorico($data);
        $this->assertKilometrajeValido($data);
        $items = $this->parseItems($data);
        $lucesTablero = $this->parseLucesTablero($data);
        $data['responsable_id'] = $this->resolveResponsableId($data, $userId);
        $data['firma_digital'] = null;
        $data['resultado_general'] = $this->calcularResultadoGeneral($items);
        $data['folio'] = $this->repo->generateFolio(
            isset($data['fecha']) ? (string) $data['fecha'] : null
        );
        $data['nivel_combustible'] = $this->parseNivelCombustible($data);
        $data = $this->normalizeTanqueSecundario($data);
        $id = $this->repo->createWithItems($data, $items, $lucesTablero);
        if (empty($data['es_historico'])) {
            $this->vehiculos->updateKilometraje((int) $data['vehiculo_id'], (int) $data['kilometraje'], $userId);
            $this->vehiculos->syncLucesTablero((int) $data['vehiculo_id'], $lucesTablero, 'inspeccion', $id);
            $this->generarAlertas((int) $data['vehiculo_id'], $id, $items);
        }
        AuditService::log('CREATE', 'inspecciones', $id, null, ['vehiculo_id' => $data['vehiculo_id']]);
        return $id;
    }

    public function update(int $id, array $data, int $userId): ?string
    {
        try {
            $before = $this->repo->findWithItems($id);
            if ($before === null) {
                return 'Inspección no encontrada.';
            }

            $data = $this->normalizeHistorico($data);
            $merged = array_merge($before, $data);
            $merged['vehiculo_id'] = (int) ($data['vehiculo_id'] ?? $before['vehiculo_id']);
            $this->assertKilometrajeValido($merged);

            $items = $this->parseItems($data);
            $lucesTablero = $this->parseLucesTablero($data);
            $data['responsable_id'] = $this->resolveResponsableId(
                $data,
                (int) ($before['responsable_id'] ?? $userId)
            );
            $data['firma_digital'] = $before['firma_digital'] ?? null;
            $data['resultado_general'] = $this->calcularResultadoGeneral($items);
            $data['folio'] = $before['folio'];
            $data['nivel_combustible'] = $this->parseNivelCombustible($data);
            $data = $this->normalizeTanqueSecundario($data);

            $wasHistoric = !empty($before['es_historico']);
            $isHistoric = !empty($data['es_historico']);
            $oldVehiculoId = (int) $before['vehiculo_id'];
            $newVehiculoId = (int) ($data['vehiculo_id'] ?? $oldVehiculoId);

            $this->repo->updateWithItems($id, array_merge($before, $data), $items, $lucesTablero);

            if (!$wasHistoric) {
                $this->vehiculos->clearLucesTableroIfOrigin($oldVehiculoId, 'inspeccion', $id);
            }
            if (!$isHistoric) {
                $this->vehiculos->syncLucesTablero($newVehiculoId, $lucesTablero, 'inspeccion', $id);
                $this->vehiculos->updateKilometraje($newVehiculoId, (int) $data['kilometraje'], $userId);
            }

            AuditService::log('UPDATE', 'inspecciones', $id, $before, $data);
            return null;
        } catch (\InvalidArgumentException $e) {
            throw $e;
        } catch (\RuntimeException $e) {
            throw $e;
        } catch (\Throwable $e) {
            return user_facing_error($e, 'No se pudo actualizar la inspección.');
        }
    }

    private function resolveResponsableId(array $data, int $fallbackUserId): int
    {
        $id = (int) ($data['responsable_id'] ?? 0);
        if ($id <= 0) {
            $id = $fallbackUserId;
        }
        if ($id <= 0) {
            throw new \RuntimeException('Seleccione quién realizó la inspección.');
        }

        return $id;
    }

    private function normalizeHistorico(array $data): array
    {
        $data['es_historico'] = !empty($data['es_historico']) ? 1 : 0;
        return $data;
    }

    private function assertKilometrajeValido(array $data): void
    {
        if (!empty($data['es_historico'])) {
            return;
        }

        $vehiculoId = (int) ($data['vehiculo_id'] ?? 0);
        if ($vehiculoId <= 0) {
            throw new \RuntimeException('Seleccione un vehículo.');
        }

        $vehiculo = $this->vehiculos->findById($vehiculoId);
        if ($vehiculo === null) {
            throw new \RuntimeException('Vehículo no encontrado.');
        }

        $km = (int) ($data['kilometraje'] ?? 0);
        $kmActual = (int) $vehiculo['kilometraje_actual'];
        if ($km < $kmActual) {
            throw new \RuntimeException(
                'El kilometraje (' . number_format($km) . ' km) no puede ser menor al actual del vehículo ('
                . number_format($kmActual) . ' km). Marque «Inspección olvidada» si la inspección fue con menor kilometraje.'
            );
        }
    }

    private function parseItems(array $data): array
    {
        $items = [];
        foreach (InspeccionRepository::INSPECCION_ITEMS as $item) {
            $codigo = $item['codigo'];
            $items[] = [
                'item_codigo' => $codigo,
                'item_nombre' => $item['nombre'],
                'calificacion' => $data['items'][$codigo] ?? 'bueno',
                'observaciones' => $data['obs_items'][$codigo] ?? null,
            ];
        }
        return $items;
    }

    private function parseLucesTablero(array $data): array
    {
        $selected = $data['luces_tablero'] ?? [];
        if (!is_array($selected)) {
            return [];
        }

        $validCodes = array_column(InspeccionRepository::LUCES_TABLERO, 'codigo');
        $luces = [];
        foreach ($selected as $codigo) {
            $codigo = (string) $codigo;
            if (in_array($codigo, $validCodes, true)) {
                $luces[] = $codigo;
            }
        }

        return array_values(array_unique($luces));
    }

    private function parseNivelCombustible(array $data): ?float
    {
        $raw = trim((string) ($data['nivel_combustible'] ?? ''));
        if ($raw === '') {
            return null;
        }

        $porcentaje = combustible_fraccion_a_porcentaje($raw);
        if ($porcentaje === null) {
            throw new \InvalidArgumentException(
                'El combustible debe indicarse en porcentaje: 0, 25, 50, 75 o 100.'
            );
        }

        return $porcentaje;
    }

    private function normalizeTanqueSecundario(array $data): array
    {
        $raw = $data['tanque_secundario'] ?? 0;
        $tiene = in_array($raw, [1, '1', true, 'on', 'si'], true) ? 1 : 0;
        $data['tanque_secundario'] = $tiene;
        if ($tiene !== 1) {
            $data['tanque_secundario_nivel'] = null;
            return $data;
        }

        $nivel = $this->parseNivelCombustible([
            'nivel_combustible' => $data['tanque_secundario_nivel'] ?? '',
        ]);
        if ($nivel === null) {
            throw new \InvalidArgumentException('Indique cuánto tiene el tanque secundario.');
        }
        $data['tanque_secundario_nivel'] = $nivel;

        return $data;
    }

    private function calcularResultadoGeneral(array $items): string
    {
        $malos = $regulares = 0;
        foreach ($items as $item) {
            if ($item['calificacion'] === 'malo') {
                $malos++;
            } elseif ($item['calificacion'] === 'regular') {
                $regulares++;
            }
        }
        if ($malos > 0) {
            return 'rechazada';
        }
        if ($regulares >= 3) {
            return 'condicionada';
        }
        return 'aprobada';
    }

    private function generarAlertas(int $vehiculoId, int $inspeccionId, array $items): void
    {
        $vehiculo = $this->vehiculos->findById($vehiculoId);
        foreach ($items as $item) {
            if ($item['calificacion'] === 'malo') {
                $tipo = 'inspeccion_' . $item['item_codigo'];
                if (!$this->alertas->existsActive($vehiculoId, $tipo)) {
                    $this->alertas->create([
                        'vehiculo_id' => $vehiculoId,
                        'tipo' => $tipo,
                        'titulo' => 'Inspección: ' . $item['item_nombre'] . ' en mal estado',
                        'mensaje' => 'Vehículo ' . ($vehiculo['numero_economico'] ?? $vehiculoId) . ' — ítem MALO.',
                        'nivel' => 'rojo',
                    ]);
                }
            }
        }
    }

    /** @param array<string, mixed> $inspeccion */
    private function eliminarArchivosInspeccion(array $inspeccion): void
    {
        foreach (['firma_digital', 'documento_ruta'] as $campo) {
            $this->borrarArchivo((string) ($inspeccion[$campo] ?? ''));
        }

        foreach ($inspeccion['fotos'] ?? [] as $foto) {
            $rutaFoto = trim((string) ($foto['ruta'] ?? ''));
            if ($rutaFoto === '') {
                continue;
            }
            $this->borrarArchivo($rutaFoto);
        }
    }

    private function borrarArchivo(string $ruta): void
    {
        $ruta = trim($ruta);
        if ($ruta === '') {
            return;
        }
        $path = storage_path('uploads/' . ltrim($ruta, '/'));
        if (is_file($path)) {
            @unlink($path);
        }
    }
}
