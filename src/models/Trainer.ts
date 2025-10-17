import { Pokemon } from "./Pokemon";

export class Trainer {
    constructor(
        public id: number,
        public name: string,
        public level: number,
        public experience: number,
        public pokemons: Pokemon[] = []
    ) {}

    addPokemon(p: Pokemon): void {
        this.pokemons.push(p);
    }

    healAll(): void {
        this.pokemons.forEach(p => p.heal());
    }

    gainExperience(xp: number): void {
        this.experience += xp;
        while (this.experience >= 10) {
            this.experience -= 10;
            this.level += 1;
        }
    }

    strongestByHP(): Pokemon | null {
        if (this.pokemons.length === 0) return null;
        return this.pokemons.reduce((max, p) => (p.lifePoint > max.lifePoint ? p : max));
    }
}