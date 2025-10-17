export class Attack {
    constructor(
        public id: number,
        public name: string,
        public damage: number,
        public usageLimit: number
    ) {}

    pretty(): string {
        return `${this.name} — ${this.damage} dmg, ${this.usageLimit} uses`;
    }
}