-- Operator decision 2026-12-06 (rulings.md, "prefer uncensored anime"): CF Uncensored +2000 on both anime profiles.
-- The CF matches Uncut, Unrated, Uncensored or AT-X in the release title. Upstream default is 0.
-- +2000 beats any tier gap, so an uncensored release from a non-banned group wins over a censored one from a
-- better group. Blocks (banned groups, upscales, DV without fallback) still apply.

DELETE FROM quality_profile_custom_formats WHERE quality_profile_name = '[Anime] 1080p Radarr' AND custom_format_name = 'Uncensored' AND arr_type = 'radarr';
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Radarr', 'Uncensored', 'radarr', 2000);
DELETE FROM quality_profile_custom_formats WHERE quality_profile_name = '[Anime] 1080p Sonarr' AND custom_format_name = 'Uncensored' AND arr_type = 'sonarr';
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Sonarr', 'Uncensored', 'sonarr', 2000);
