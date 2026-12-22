import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import * as ExcelJS from 'exceljs';
import * as crypto from 'crypto';
import * as fs from 'fs';
import * as os from 'os';
import * as path from 'path';

export interface ExcelColumnSpec {
  header: string;
  key: string;
  width?: number;
  numFmt?: string;
}

export interface ExcelSheetSpec {
  name: string;
  title?: string;
  subtitle?: string;
  columns: ExcelColumnSpec[];
  rows: Record<string, unknown>[];
}

export interface GeneratedExcelFile {
  filePath: string;
  downloadName: string;
  cleanup: () => Promise<void>;
}

const TEMP_DIR_NAME = 'playxera-exports';
const STALE_FILE_AGE_MS = 15 * 60 * 1000;
const FORMULA_PREFIX_RE = /^[=+\-@\t\r]/;
const EXCEL_INVALID_SHEET_CHARS_RE = /[\\/?*:[\]]/g;

export function sanitizeExcelCell(value: unknown): string | number | boolean | Date | null {
  if (value === null || value === undefined) return null;
  if (typeof value === 'number') return Number.isFinite(value) ? value : null;
  if (typeof value === 'boolean') return value;
  if (value instanceof Date) return Number.isNaN(value.getTime()) ? null : value;

  const str = typeof value === 'string' ? value : String(value);
  // Prevent Excel/LibreOffice formula injection (DDE / CSV-style payloads)
  return FORMULA_PREFIX_RE.test(str) ? `'${str}` : str;
}

export function sanitizeDownloadFilename(rawName: string): string {
  const base = rawName.replace(/\.xlsx$/i, '');
  const cleaned = base
    .replace(/[^a-zA-Z0-9._-]+/g, '_')
    .replace(/^[_.-]+|[_.-]+$/g, '')
    .slice(0, 80);
  return `${cleaned || 'playxera_export'}.xlsx`;
}

function sanitizeSheetName(rawName: string): string {
  const cleaned = rawName.replace(EXCEL_INVALID_SHEET_CHARS_RE, ' ').trim();
  return (cleaned || 'Report').slice(0, 31);
}

@Injectable()
export class ExcelBuilderService implements OnModuleInit {
  private readonly logger = new Logger(ExcelBuilderService.name);
  private readonly tempDir = path.join(os.tmpdir(), TEMP_DIR_NAME);

  async onModuleInit(): Promise<void> {
    await this.ensureTempDir();
    await this.cleanupStaleTempFiles();
  }

  private async ensureTempDir(): Promise<void> {
    await fs.promises.mkdir(this.tempDir, { recursive: true, mode: 0o700 });
  }

  private async cleanupStaleTempFiles(): Promise<void> {
    try {
      const entries = await fs.promises.readdir(this.tempDir);
      const now = Date.now();
      await Promise.all(
        entries.map(async (entry) => {
          if (!entry.endsWith('.xlsx')) return;
          const fullPath = path.join(this.tempDir, entry);
          try {
            const stat = await fs.promises.stat(fullPath);
            if (stat.isFile() && now - stat.mtimeMs > STALE_FILE_AGE_MS) {
              await fs.promises.unlink(fullPath);
            }
          } catch {
            // File may already be deleted concurrently
          }
        }),
      );
    } catch (err) {
      this.logger.warn(`Could not sweep stale temp exports: ${(err as Error).message}`);
    }
  }

  async buildTempWorkbook(
    sheets: ExcelSheetSpec[],
    rawFilename: string,
  ): Promise<GeneratedExcelFile> {
    await this.ensureTempDir();

    const workbook = new ExcelJS.Workbook();
    workbook.creator = 'Playxera';
    workbook.created = new Date();
    workbook.modified = new Date();

    const usedNames = new Set<string>();

    for (const sheetSpec of sheets) {
      let sheetName = sanitizeSheetName(sheetSpec.name);
      let suffix = 1;
      while (usedNames.has(sheetName.toLowerCase())) {
        const tag = `_${suffix++}`;
        sheetName = `${sanitizeSheetName(sheetSpec.name).slice(0, 31 - tag.length)}${tag}`;
      }
      usedNames.add(sheetName.toLowerCase());

      const ws = workbook.addWorksheet(sheetName);
      const colCount = Math.max(1, sheetSpec.columns.length);

      let headerRowIndex = 1;
      if (sheetSpec.title) {
        ws.mergeCells(headerRowIndex, 1, headerRowIndex, colCount);
        const titleCell = ws.getCell(headerRowIndex, 1);
        titleCell.value = sanitizeExcelCell(sheetSpec.title);
        titleCell.font = { bold: true, size: 14, color: { argb: 'FF0F172A' } };
        titleCell.alignment = { vertical: 'middle', horizontal: 'left' };
        ws.getRow(headerRowIndex).height = 24;
        headerRowIndex += 1;
      }

      if (sheetSpec.subtitle) {
        ws.mergeCells(headerRowIndex, 1, headerRowIndex, colCount);
        const subCell = ws.getCell(headerRowIndex, 1);
        subCell.value = sanitizeExcelCell(sheetSpec.subtitle);
        subCell.font = { italic: true, size: 10, color: { argb: 'FF475569' } };
        subCell.alignment = { vertical: 'middle', horizontal: 'left', wrapText: true };
        ws.getRow(headerRowIndex).height = 18;
        headerRowIndex += 1;
      }

      if (sheetSpec.title || sheetSpec.subtitle) {
        headerRowIndex += 1;
      }

      // Configure column widths and number formats
      sheetSpec.columns.forEach((col, idx) => {
        const column = ws.getColumn(idx + 1);
        column.width = col.width ?? Math.max(14, Math.min(40, col.header.length + 6));
        if (col.numFmt) {
          column.numFmt = col.numFmt;
        }
      });

      // Header row
      const headerRow = ws.getRow(headerRowIndex);
      sheetSpec.columns.forEach((col, idx) => {
        const cell = headerRow.getCell(idx + 1);
        cell.value = sanitizeExcelCell(col.header);
        cell.font = { bold: true, color: { argb: 'FFFFFFFF' }, size: 11 };
        cell.fill = {
          type: 'pattern',
          pattern: 'solid',
          fgColor: { argb: 'FF1E293B' },
        };
        cell.alignment = { vertical: 'middle', horizontal: 'left' };
        cell.border = {
          bottom: { style: 'thin', color: { argb: 'FF0F172A' } },
        };
      });
      headerRow.height = 22;

      // Data rows
      sheetSpec.rows.forEach((rowObj, rowOffset) => {
        const excelRow = ws.getRow(headerRowIndex + 1 + rowOffset);
        sheetSpec.columns.forEach((col, colIdx) => {
          const cell = excelRow.getCell(colIdx + 1);
          cell.value = sanitizeExcelCell(rowObj[col.key]);
          if (col.numFmt) {
            cell.numFmt = col.numFmt;
          }
          cell.alignment = { vertical: 'middle', horizontal: 'left' };
          if (rowOffset % 2 === 1) {
            cell.fill = {
              type: 'pattern',
              pattern: 'solid',
              fgColor: { argb: 'FFF8FAFC' },
            };
          }
        });
      });

      // Freeze header row and enable auto-filter
      ws.views = [{ state: 'frozen', ySplit: headerRowIndex }];
      ws.autoFilter = {
        from: { row: headerRowIndex, column: 1 },
        to: { row: headerRowIndex, column: colCount },
      };
    }

    const tempFilename = `export-${crypto.randomUUID()}.xlsx`;
    const filePath = path.join(this.tempDir, tempFilename);
    const downloadName = sanitizeDownloadFilename(rawFilename);

    let cleaned = false;
    const cleanup = async (): Promise<void> => {
      if (cleaned) return;
      cleaned = true;
      try {
        await fs.promises.unlink(filePath);
      } catch (err: any) {
        if (err?.code !== 'ENOENT') {
          this.logger.warn(`Failed to delete temp export ${filePath}: ${err.message}`);
        }
      }
    };

    try {
      await workbook.xlsx.writeFile(filePath);
    } catch (err) {
      await cleanup();
      throw err;
    }

    return { filePath, downloadName, cleanup };
  }
}
