import { readdirSync, readFileSync } from "fs";
import { join } from "path";
import { pool } from "./db";

// Petite table pour suivre l'état des migrations
async function ensureMigrationsTable() {
    await pool.query(`
    CREATE TABLE IF NOT EXISTS _migrations (
      id SERIAL PRIMARY KEY,
      filename TEXT NOT NULL UNIQUE,
      run_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
    );
  `);
}

async function getRanMigrations(): Promise<Set<string>> {
    const res = await pool.query(`SELECT filename FROM _migrations ORDER BY id ASC;`);
    return new Set(res.rows.map(r => r.filename as string));
}

async function run() {
    await ensureMigrationsTable();

    const dir = join(process.cwd(), "migrations");
    const files = readdirSync(dir)
        .filter(f => f.endsWith(".sql"))
        .sort(); // ordre alpha: 001_, 002_, ...

    const ran = await getRanMigrations();

    for (const file of files) {
        if (ran.has(file)) continue;

        const full = join(dir, file);
        const sql = readFileSync(full, "utf8");
        console.log(`Applying migration: ${file}`);
        try {
            await pool.query("BEGIN");
            await pool.query(sql);
            await pool.query("INSERT INTO _migrations (filename) VALUES ($1)", [file]);
            await pool.query("COMMIT");
            console.log(`✔ Done: ${file}`);
        } catch (e) {
            await pool.query("ROLLBACK");
            console.error(`✖ Failed: ${file}`, e);
            process.exit(1);
        }
    }

    console.log("All migrations up to date.");
    await pool.end();
}

run().catch((e) => {
    console.error(e);
    process.exit(1);
});