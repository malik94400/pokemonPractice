import { Pool } from "pg";
import dotenv from "dotenv";
dotenv.config();

if (!process.env.DATABASE_URL) {
    throw new Error("DATABASE_URL manquant dans .env");
}

export const pool = new Pool({
    connectionString: process.env.DATABASE_URL,
});

export async function pingDB() {
    const res = await pool.query("SELECT 1 as ok");
    return res.rows[0].ok === 1;
}