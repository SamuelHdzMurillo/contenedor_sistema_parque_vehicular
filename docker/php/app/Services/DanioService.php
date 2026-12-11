<?php

declare(strict_types=1);

namespace App\Services;

use App\Helpers\FileUploader;
use App\Repositories\BaseRepository;
use App\Repositories\CatalogoRepository;
use App\Services\AuditService;

final class DanioService extends BaseRepository
{
    public function __construct(
        private readonly CatalogoRepository $catalogos = new CatalogoRepository(),
    ) {
        parent::__construct();
    }
    public function paginate(int $page = 1, ?string $estado = null, ?string $search = null, ?int $anio = null): array
    {
        $perPage = 15;
        $offset = ($page - 1) * $perPage;
        $params = [];
        $where = 'WHERE 1=1';
        if ($estado) {
            $where .= ' AND d.estado = ?';
            $params[] = $estado;
        }
        if ($anio !== null) {
            $where .= ' AND YEAR(d.created_at) = ?';
            $params[] = $anio;
        }
        if ($search !== null && $search !== '') {
            $where .= ' AND (v.numero_economico LIKE ? OR v.placas LIKE ? OR d.tipo_dano LIKE ? OR d.ubicacion LIKE ? OR d.descripcion LIKE ?)';
            $term = '%' . $search . '%';
            array_push($params, $term, $term, $term, $term, $term);
        }
        $from = 'FROM danios d JOIN vehiculos v ON v.id = d.vehiculo_id';
        $total = (int) ($this->fetchOne("SELECT COUNT(*) AS c {$from} {$where}", $params)['c'] ?? 0);
        $params[] = $perPage;
        $params[] = $offset;
        $rows = $this->fetchAll(
            "SELECT d.*, v.numero_economico, v.placas
             {$from}
             {$where} ORDER BY d.created_at DESC LIMIT ? OFFSET ?",
            $params
        );
        $anios = $this->fetchAll(
            'SELECT DISTINCT YEAR(created_at) AS anio FROM danios WHERE created_at IS NOT NULL ORDER BY anio DESC'
        );

        return [
            'data' => $rows,
            'total' => $total,
            'page' => $page,
            'per_page' => $perPage,
            'anios' => listado_anios(array_column($anios, 'anio')),
        ];
    }

    public function find(int $id): ?array
    {
        $danio = $this->fetchOne(
            'SELECT d.*, v.numero_economico, v.placas FROM danios d JOIN vehiculos v ON v.id = d.vehiculo_id WHERE d.id = ?',
            [$id]
        );
        if ($danio === null) {
            return null;
        }
        return [
            'danio' => $danio,
            'fotos' => $this->fetchAll('SELECT * FROM danio_fotos WHERE danio_id = ?', [$id]),
            'seguimiento' => $this->fetchAll(
                'SELECT ds.*, CONCAT(u.nombre, " ", u.apellido_paterno) AS usuario
                 FROM danio_seguimiento ds JOIN users u ON u.id = ds.user_id
                 WHERE ds.danio_id = ? ORDER BY ds.created_at DESC',
                [$id]
            ),
        ];
    }

    public function getFormData(): array
    {
        return [
            'vehiculos' => $this->catalogos->getVehiculosCatalogo(),
        ];
    }

    public function getFormDataForEdit(int $id): ?array
    {
        $danio = $this->fetchOne(
            'SELECT d.*, v.numero_economico, v.placas FROM danios d JOIN vehiculos v ON v.id = d.vehiculo_id WHERE d.id = ?',
            [$id]
        );
        if ($danio === null) {
            return null;
        }

        return array_merge($this->getFormData(), ['danio' => $danio]);
    }

    public function create(array $data, int $userId): int
    {
        $this->execute(
            'INSERT INTO danios (vehiculo_id, tipo_dano, ubicacion, descripcion, estado, reportado_por)
             VALUES (?, ?, ?, ?, "reportado", ?)',
            [(int) $data['vehiculo_id'], $data['tipo_dano'], $data['ubicacion'], $data['descripcion'], $userId]
        );
        $id = (int) $this->lastInsertId();
        $files = $this->normalizeFiles($data);
        $this->storeFotos($id, $files);
        AuditService::log('INSERT', 'danios', $id, null, $data);
        return $id;
    }

    /** @param list<array> $files */
    private function storeFotos(int $id, array $files): int
    {
        $subidas = 0;
        foreach ($files as $file) {
            if (!is_array($file)) {
                continue;
            }
            $ruta = FileUploader::uploadImage($file, 'danios/' . $id);
            if ($ruta === null) {
                continue;
            }
            $this->execute('INSERT INTO danio_fotos (danio_id, ruta) VALUES (?, ?)', [$id, $ruta]);
            $subidas++;
        }
        return $subidas;
    }

    /** @return list<array> */
    private function normalizeFiles(array $data): array
    {
        $files = $data['fotos'] ?? null;
        if (is_array($files) && isset($files[0])) {
            return $files;
        }
        $single = $data['foto'] ?? null;
        if (is_array($single) && isset($single['tmp_name'])) {
            return [$single];
        }
        return [];
    }

    /** @param list<array> $files */
    public function addFotos(int $id, array $files): int
    {
        if ($this->fetchOne('SELECT id FROM danios WHERE id = ?', [$id]) === null) {
            throw new \RuntimeException('Daño no encontrado.');
        }
        if ($files === []) {
            throw new \RuntimeException('Seleccione al menos una imagen.');
        }
        $count = $this->storeFotos($id, $files);
        if ($count === 0) {
            throw new \RuntimeException('No se pudo cargar ninguna imagen.');
        }
        AuditService::log('INSERT', 'danio_fotos', $id, null, ['fotos' => $count]);
        return $count;
    }

    public function deleteFoto(int $danioId, int $fotoId): void
    {
        $foto = $this->fetchOne('SELECT * FROM danio_fotos WHERE id = ? AND danio_id = ?', [$fotoId, $danioId]);
        if ($foto === null) {
            throw new \RuntimeException('Fotografía no encontrada.');
        }
        $this->execute('DELETE FROM danio_fotos WHERE id = ?', [$fotoId]);
        $path = storage_path('uploads/' . ltrim((string) $foto['ruta'], '/'));
        if (is_file($path)) {
            unlink($path);
        }
        AuditService::log('DELETE', 'danio_fotos', $fotoId, $foto, null);
    }

    public function update(int $id, array $data): ?string
    {
        $danio = $this->fetchOne('SELECT * FROM danios WHERE id = ?', [$id]);
        if ($danio === null) {
            return 'Registro de daño no encontrado.';
        }

        $vehiculoId = (int) ($data['vehiculo_id'] ?? 0);
        $tipoDano = trim((string) ($data['tipo_dano'] ?? ''));
        $ubicacion = trim((string) ($data['ubicacion'] ?? ''));
        $descripcion = trim((string) ($data['descripcion'] ?? ''));

        $tiposValidos = ['golpe', 'rayon', 'cristal', 'defensa', 'faro', 'interior', 'llanta'];
        if ($vehiculoId <= 0) {
            return 'Seleccione un vehículo.';
        }
        if ($this->fetchOne('SELECT id FROM vehiculos WHERE id = ?', [$vehiculoId]) === null) {
            return 'Vehículo no encontrado.';
        }
        if (!in_array($tipoDano, $tiposValidos, true)) {
            return 'Tipo de daño no válido.';
        }
        if ($ubicacion === '' || $descripcion === '') {
            return 'Complete ubicación y descripción.';
        }

        $this->execute(
            'UPDATE danios SET vehiculo_id = ?, tipo_dano = ?, ubicacion = ?, descripcion = ? WHERE id = ?',
            [$vehiculoId, $tipoDano, $ubicacion, $descripcion, $id]
        );
        AuditService::log('UPDATE', 'danios', $id, $danio, [
            'vehiculo_id' => $vehiculoId,
            'tipo_dano' => $tipoDano,
            'ubicacion' => $ubicacion,
            'descripcion' => $descripcion,
        ]);

        return null;
    }

    public function updateEstado(int $id, string $estado, int $userId, ?string $comentario = null): ?string
    {
        $danio = $this->fetchOne('SELECT * FROM danios WHERE id = ?', [$id]);
        if ($danio === null) {
            return 'Daño no encontrado.';
        }
        $estadosValidos = ['reportado', 'en_evaluacion', 'en_reparacion', 'reparado', 'cerrado_sin_accion'];
        if (!in_array($estado, $estadosValidos, true)) {
            return 'Estado no válido.';
        }
        $this->execute('UPDATE danios SET estado = ? WHERE id = ?', [$estado, $id]);
        $this->execute(
            'INSERT INTO danio_seguimiento (danio_id, estado_anterior, estado_nuevo, comentario, user_id)
             VALUES (?, ?, ?, ?, ?)',
            [$id, $danio['estado'], $estado, $comentario, $userId]
        );
        AuditService::log('UPDATE', 'danios', $id, $danio, ['estado' => $estado]);
        return null;
    }

    public function cargarDocumento(int $id, ?array $file): ?string
    {
        $danio = $this->fetchOne('SELECT * FROM danios WHERE id = ?', [$id]);
        if ($danio === null) {
            return 'Registro de daño no encontrado.';
        }
        if ($file === null) {
            return 'Debe seleccionar el PDF firmado.';
        }

        try {
            $ruta = FileUploader::uploadDocument($file, 'danios/documentos');
            if ($ruta === null) {
                return 'No se pudo guardar el documento.';
            }

            $anterior = trim((string) ($danio['documento_ruta'] ?? ''));
            $this->execute('UPDATE danios SET documento_ruta = ? WHERE id = ?', [$ruta, $id]);
            if ($anterior !== '' && $anterior !== $ruta) {
                $path = storage_path('uploads/' . ltrim($anterior, '/'));
                if (is_file($path)) {
                    @unlink($path);
                }
            }

            AuditService::log('UPDATE', 'danios', $id, null, ['documento_ruta' => $ruta]);
            return null;
        } catch (\Throwable $e) {
            return user_facing_error($e, 'No se pudo guardar el documento firmado.');
        }
    }

    public function eliminar(int $id): ?string
    {
        $danio = $this->fetchOne('SELECT * FROM danios WHERE id = ?', [$id]);
        if ($danio === null) {
            return 'Registro de daño no encontrado.';
        }

        try {
            $fotos = $this->fetchAll('SELECT * FROM danio_fotos WHERE danio_id = ?', [$id]);
            foreach ($fotos as $foto) {
                $path = storage_path('uploads/' . ltrim((string) $foto['ruta'], '/'));
                if (is_file($path)) {
                    unlink($path);
                }
            }
            $documento = trim((string) ($danio['documento_ruta'] ?? ''));
            if ($documento !== '') {
                $docPath = storage_path('uploads/' . ltrim($documento, '/'));
                if (is_file($docPath)) {
                    unlink($docPath);
                }
            }
            $this->execute('DELETE FROM danio_fotos WHERE danio_id = ?', [$id]);
            $this->execute('DELETE FROM danio_seguimiento WHERE danio_id = ?', [$id]);
            $this->execute('DELETE FROM danios WHERE id = ?', [$id]);
            AuditService::log('DELETE', 'danios', $id, $danio, null);
            return null;
        } catch (\Throwable $e) {
            return user_facing_error($e, 'No se pudo eliminar el daño.');
        }
    }
}
