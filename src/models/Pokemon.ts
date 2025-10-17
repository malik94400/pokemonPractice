import { LearnedAttack } from "./LearnedAttack";

export class Pokemon {
    constructor(
        public id: number,
        public name: string,
        public lifePoint: number,
        public maxLifePoint: number,
        public trainerId: number | null,
        public attacks: LearnedAttack[] = []
    ) {}

    isKO(): boolean {
        return this.lifePoint <= 0;
    }

    heal(): void {
        this.lifePoint = this.maxLifePoint;
        this.attacks.forEach(a => a.resetUsage());
    }

    learnAttack(newLearned: LearnedAttack): void {
        const names = new Set(this.attacks.map(a => a.attack.name));
        if (names.has(newLearned.attack.name)) throw new Error("Attack already learned");
        if (this.attacks.length >= 4) throw new Error("Max 4 attacks per Pokémon");
        this.attacks.push(newLearned);
    }

    /** Attaque aléatoire parmi celles encore utilisables */
    randomAvailableAttack(): LearnedAttack | null {
        const avail = this.attacks.filter(a => a.canUse());
        if (avail.length === 0) return null;
        return avail[Math.floor(Math.random() * avail.length)];
    }

    receiveDamage(amount: number): void {
        this.lifePoint = Math.max(0, this.lifePoint - amount);
    }
}