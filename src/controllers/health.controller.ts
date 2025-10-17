import { Request, Response } from "express";
import { pingDB } from "../config/db";

export async function health(req: Request, res: Response) {
    try {
        const dbOk = await pingDB();
        res.json({ status: "ok", db: dbOk ? "connected" : "down" });
    } catch (e) {
        res.status(500).json({ status: "error", message: (e as Error).message });
    }
}