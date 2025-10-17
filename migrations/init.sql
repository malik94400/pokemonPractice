-- Transaction pour sécurité
BEGIN;

-- Dresseurs
CREATE TABLE IF NOT EXISTS trainers (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    level INTEGER NOT NULL DEFAULT 1 CHECK (level >= 1),
    experience INTEGER NOT NULL DEFAULT 0 CHECK (experience >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Pokémons
CREATE TABLE IF NOT EXISTS pokemons (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    life_point INTEGER NOT NULL CHECK (life_point >= 0),
    max_life_point INTEGER NOT NULL CHECK (max_life_point > 0),
    trainer_id INTEGER REFERENCES trainers(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT life_not_exceed_max CHECK (life_point <= max_life_point)
);

CREATE INDEX IF NOT EXISTS pokemons_trainer_idx ON pokemons(trainer_id);


-- Attaques (templates)
CREATE TABLE IF NOT EXISTS attacks (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    damage INTEGER NOT NULL CHECK (damage >= 0),
    usage_limit INTEGER NOT NULL CHECK (usage_limit > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Attaques apprises par un Pokémon (instances)
CREATE TABLE IF NOT EXISTS learned_attacks (
                                               id SERIAL PRIMARY KEY,
                                               pokemon_id INTEGER NOT NULL REFERENCES pokemons(id) ON DELETE CASCADE,
    attack_id INTEGER NOT NULL REFERENCES attacks(id) ON DELETE RESTRICT,
    usage_count INTEGER NOT NULL DEFAULT 0 CHECK (usage_count >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    -- Pas deux fois la même attaque sur un même Pokémon
    CONSTRAINT learned_attacks_unique UNIQUE (pokemon_id, attack_id)
    );

CREATE INDEX IF NOT EXISTS learned_attacks_pokemon_idx ON learned_attacks(pokemon_id);
CREATE INDEX IF NOT EXISTS learned_attacks_attack_idx ON learned_attacks(attack_id);

-- Déclencheurs updated_at
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trainers_set_updated_at
    BEFORE UPDATE ON trainers
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER pokemons_set_updated_at
    BEFORE UPDATE ON pokemons
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER attacks_set_updated_at
    BEFORE UPDATE ON attacks
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER learned_attacks_set_updated_at
    BEFORE UPDATE ON learned_attacks
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

COMMIT;
