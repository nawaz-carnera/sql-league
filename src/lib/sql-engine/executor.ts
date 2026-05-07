import type { Database, SqlJsStatic } from 'sql.js';
import type { ExecutionResult } from '@/types';

let SQL: SqlJsStatic | null = null;

// Lazily initializes and caches the sql.js WASM engine (loads once per page).
async function getSql(): Promise<SqlJsStatic> {
  if (SQL) return SQL;
  const initSqlJs = (await import('sql.js')).default;
  SQL = await initSqlJs({ locateFile: () => '/sql-wasm.wasm' });
  return SQL;
}

// Runs schemaSql to set up tables then executes userSql in an isolated in-browser SQLite DB.
export async function executeQuery(
  schemaSql: string,
  userSql: string
): Promise<ExecutionResult> {
  let db: Database | null = null;
  try {
    const sql = await getSql();
    db = new sql.Database();
    db.run(schemaSql);
    const results = db.exec(userSql);
    if (results.length === 0) return { rows: [], error: null };

    const { columns, values } = results[0];
    const rows = values.map((row) => {
      const obj: Record<string, unknown> = {};
      columns.forEach((col, i) => { obj[col] = row[i]; });
      return obj;
    });
    return { rows, error: null };
  } catch (err) {
    return { rows: [], error: (err as Error).message };
  } finally {
    db?.close();
  }
}
