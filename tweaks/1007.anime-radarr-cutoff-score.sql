-- Operator decision 2026-12-06 (rulings.md, item 3): Radarr anime cutoff score 2500 (10000 was unreachable; peak about
-- 3400 with Uncensored). The Sonarr copy stays at 3000 (tweak 1001). Runs after 1000, which creates the copy.
UPDATE quality_profiles SET upgrade_until_score = 2500 WHERE name = '[Anime] 1080p Radarr';
