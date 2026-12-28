-- Operator 2026-12-28: Sonarr anime should prefer dual audio when the file is only SLIGHTLY larger.
-- Dual audio alone scores +400 (1005) and x265 +500 (1004), so a Japanese-only x265 file beat or tied a dual-audio one.
-- This local CF adds +800 to a dual-audio single episode of at most 1.25 GiB, so it beats any Japanese-only web release.
-- Usual x264 dual-audio web episodes (1.4 GB and up) get no bonus and do not replace a small file.
-- The dual-audio conditions are copied from 'Anime Dual Audio' at each compile, so upstream regex changes flow through.
-- Release type single_episode is required because Sonarr scores Size on the whole download (see 1012).

DELETE FROM quality_profile_custom_formats WHERE custom_format_name = 'Anime Dual Audio Compact';
DELETE FROM condition_sizes WHERE custom_format_name = 'Anime Dual Audio Compact';
DELETE FROM condition_release_types WHERE custom_format_name = 'Anime Dual Audio Compact';
DELETE FROM condition_patterns WHERE custom_format_name = 'Anime Dual Audio Compact';
DELETE FROM condition_languages WHERE custom_format_name = 'Anime Dual Audio Compact';
DELETE FROM custom_format_conditions WHERE custom_format_name = 'Anime Dual Audio Compact';
DELETE FROM custom_formats WHERE name = 'Anime Dual Audio Compact';
INSERT INTO custom_formats (name, description) VALUES ('Anime Dual Audio Compact', 'Local tweak. Dual-audio single episode of at most 1.25 GiB. Sonarr only; scored +800 on the Sonarr anime profile.');

INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
SELECT 'Anime Dual Audio Compact', name, type, 'sonarr', negate, required FROM custom_format_conditions
WHERE custom_format_name = 'Anime Dual Audio' AND arr_type IN ('all', 'sonarr');
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name)
SELECT 'Anime Dual Audio Compact', p.condition_name, p.regular_expression_name FROM condition_patterns p
JOIN custom_format_conditions c ON c.custom_format_name = 'Anime Dual Audio Compact' AND c.name = p.condition_name
WHERE p.custom_format_name = 'Anime Dual Audio';
INSERT INTO condition_languages (custom_format_name, condition_name, language_name, except_language)
SELECT 'Anime Dual Audio Compact', l.condition_name, l.language_name, l.except_language FROM condition_languages l
JOIN custom_format_conditions c ON c.custom_format_name = 'Anime Dual Audio Compact' AND c.name = l.condition_name
WHERE l.custom_format_name = 'Anime Dual Audio';

INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('Anime Dual Audio Compact', 'At most 1.25 GiB', 'size', 'sonarr', 0, 1);
INSERT INTO condition_sizes (custom_format_name, condition_name, min_bytes, max_bytes) VALUES ('Anime Dual Audio Compact', 'At most 1.25 GiB', 0, 1342177280);
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('Anime Dual Audio Compact', 'Single-episode release', 'release_type', 'sonarr', 0, 1);
INSERT INTO condition_release_types (custom_format_name, condition_name, release_type) VALUES ('Anime Dual Audio Compact', 'Single-episode release', 'single_episode');

INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Sonarr', 'Anime Dual Audio Compact', 'sonarr', 800);
