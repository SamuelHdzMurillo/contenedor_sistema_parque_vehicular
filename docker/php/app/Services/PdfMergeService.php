<?php

declare(strict_types=1);

namespace App\Services;

use setasign\Fpdi\Fpdi;

final class PdfMergeService
{
    /**
     * @param list<string> $files Rutas absolutas a archivos PDF
     */
    public function mergeToFile(array $files, string $outputPath): void
    {
        if ($files === []) {
            throw new \InvalidArgumentException('No hay archivos PDF para combinar.');
        }
        foreach ($files as $file) {
            if (!is_file($file)) {
                throw new \InvalidArgumentException('Archivo no encontrado: ' . $file);
            }
        }

        $dir = dirname($outputPath);
        if (!is_dir($dir)) {
            mkdir($dir, 0755, true);
        }

        if ($this->qpdfAvailable()) {
            $this->mergeWithQpdf($files, $outputPath);
            return;
        }

        try {
            $pdf = $this->buildMergedPdf($files);
            $pdf->Output('F', $outputPath);
        } catch (\Throwable $e) {
            if (str_contains($e->getMessage(), 'compression technique which is not supported')) {
                throw new \RuntimeException(
                    'Esos PDF usan una compresión que no se puede unir en este servidor. Vuelva a guardarlos como PDF estándar e intente de nuevo.'
                );
            }
            throw $e;
        }
    }

    /**
     * @param list<string> $files Rutas absolutas a archivos PDF
     */
    public function stream(array $files, string $downloadName): never
    {
        $pdf = $this->buildMergedPdf($files);
        header('Content-Type: application/pdf');
        header('Content-Disposition: inline; filename="' . $downloadName . '"');
        header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
        header('Pragma: no-cache');
        header('Expires: 0');
        $pdf->Output('I', $downloadName);
        exit;
    }

    /**
     * @param list<string> $files
     */
    private function buildMergedPdf(array $files): Fpdi
    {
        $pdf = new Fpdi();

        foreach ($files as $file) {
            if (!is_file($file)) {
                throw new \InvalidArgumentException('Archivo no encontrado: ' . $file);
            }
            $pageCount = $pdf->setSourceFile($file);
            for ($pageNo = 1; $pageNo <= $pageCount; $pageNo++) {
                $templateId = $pdf->importPage($pageNo);
                $size = $pdf->getTemplateSize($templateId);
                $orientation = ($size['width'] > $size['height']) ? 'L' : 'P';
                $pdf->AddPage($orientation, [$size['width'], $size['height']]);
                $pdf->useTemplate($templateId);
            }
        }

        return $pdf;
    }

    private function qpdfAvailable(): bool
    {
        $output = [];
        $code = 1;
        exec('command -v qpdf 2>/dev/null', $output, $code);

        return $code === 0 && ($output[0] ?? '') !== '';
    }

    /** @param list<string> $files */
    private function mergeWithQpdf(array $files, string $outputPath): void
    {
        $pages = implode(' ', array_map(static fn (string $file): string => escapeshellarg($file), $files));
        $cmd = 'qpdf --empty --pages ' . $pages . ' -- ' . escapeshellarg($outputPath) . ' 2>&1';
        $output = [];
        $code = 1;
        exec($cmd, $output, $code);
        if (!in_array($code, [0, 3], true) || !is_file($outputPath)) {
            throw new \RuntimeException('No se pudo unir los PDF.');
        }
    }
}
