BEGIN;

-- Seed data for existing tables
-- Dresseurs
INSERT INTO trainers (name, level, experience) VALUES
('Sacha', 1, 0),
('Ondine', 1, 0)
ON CONFLICT (name) DO NOTHING;

-- Attaques (templates)
INSERT INTO attacks (name, damage, usage_limit) VALUES
('Charge', 10, 35),
('Pistolet à O', 12, 25),
('Vive-Attaque', 15, 30),
('Tonnerre', 25, 15)
ON CONFLICT (name) DO NOTHING;

-- Pokémons
INSERT INTO pokemons (name, life_point, max_life_point, trainer_id)
SELECT 'Pikachu', 35, 35, (SELECT id FROM trainers WHERE name = 'Sacha')
WHERE NOT EXISTS (SELECT 1 FROM pokemons WHERE name = 'Pikachu')
UNION ALL
SELECT 'Carapuce', 44, 44, (SELECT id FROM trainers WHERE name = 'Ondine')
WHERE NOT EXISTS (SELECT 1 FROM pokemons WHERE name = 'Carapuce');

-- Attaques apprises
-- Pikachu: Charge + Tonnerre
INSERT INTO learned_attacks (pokemon_id, attack_id, usage_count)
SELECT p.id, a.id, 0
FROM pokemons p
JOIN attacks a ON a.name IN ('Charge','Tonnerre')
WHERE p.name = 'Pikachu'
ON CONFLICT DO NOTHING;

-- Carapuce: Charge + Pistolet à O
INSERT INTO learned_attacks (pokemon_id, attack_id, usage_count)
SELECT p.id, a.id, 0
FROM pokemons p
JOIN attacks a ON a.name IN ('Charge','Pistolet à O')
WHERE p.name = 'Carapuce'
ON CONFLICT DO NOTHING;

COMMIT;