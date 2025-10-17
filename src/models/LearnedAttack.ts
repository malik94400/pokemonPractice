import { Attack } from "./Attack";

export class LearnedAttack {
    constructor(
        public id: number,
        public pokemonId: number,
        public attack: Attack,
        public usageCount: number
    ) {}

    canUse(): boolean {
        return this.usageCount < this.attack.usageLimit;
    }

    useOnce(): void {
        if (!this.canUse()) throw new Error("Usage limit reached for " + this.attack.name);
        this.usageCount += 1;
    }

    resetUsage(): void {
        this.usageCount = 0;
    }

    info(): string {
        return `${this.attack.name} (${this.usageCount}/${this.attack.usageLimit})`;
    }
}