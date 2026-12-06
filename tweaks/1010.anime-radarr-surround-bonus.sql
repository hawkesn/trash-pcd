-- Anime option B (rulings.md, operator 2026-12-06): on the Radarr anime profile a surround release must always beat a
-- stereo/mono one, without a stereo penalty and without touching the minimum (100, rated releases only).
-- Uses trash-pcd's own 5.1/6.1/7.1 Surround CFs (mutually exclusive; the conservative positive spread of this profile is
-- 15370, the sum of every positive CF), +20000 each, which is above the spread: a surround release with an empty stack
-- (20000) beats a stereo release with the full stack (at most 15370). 7.1 Atmos titles carry 7.1 and match 7.1 Surround.
-- Cutoff score 22500 = 2500 (operator ruling, Uncensored reachability) + 20000: a surround file still upgrades toward a
-- good uncensored surround release, and a stereo-only file (never above 15370) can never reach it. Runs after 1007.
DELETE FROM quality_profile_custom_formats WHERE quality_profile_name = '[Anime] 1080p Radarr' AND custom_format_name IN ('5.1 Surround', '6.1 Surround', '7.1 Surround') AND arr_type = 'radarr';
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Radarr', '5.1 Surround', 'radarr', 20000);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Radarr', '6.1 Surround', 'radarr', 20000);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Radarr', '7.1 Surround', 'radarr', 20000);
UPDATE quality_profiles SET upgrade_until_score = 22500 WHERE name = '[Anime] 1080p Radarr';
