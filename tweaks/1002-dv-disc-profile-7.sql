-- Local custom format: dual-layer disc Dolby Vision (Profile 7).
-- Carry-over rows R3, S3 (and R24 anime). Ported from the Recyclarr local CF "DV Disc (Profile 7)".
-- TRaSH's "DV (Disk)" does not cover this: it also needs release group FraMeSToR.
-- Idempotent: removes the CF and its own regexes first, then recreates them.

DELETE FROM quality_profile_custom_formats WHERE custom_format_name = 'DV Disc (Profile 7)';
DELETE FROM condition_patterns WHERE custom_format_name = 'DV Disc (Profile 7)';
DELETE FROM condition_sources WHERE custom_format_name = 'DV Disc (Profile 7)';
DELETE FROM custom_format_conditions WHERE custom_format_name = 'DV Disc (Profile 7)';
DELETE FROM custom_formats WHERE name = 'DV Disc (Profile 7)';
DELETE FROM regular_expressions WHERE name IN ('DV Disc P7 - Dolby Vision', 'DV Disc P7 - Not Hybrid', 'DV Disc P7 - Not Hybrid Release Group', 'DV Disc P7 - Not Profile 8');

INSERT INTO regular_expressions (name, pattern, description) VALUES ('DV Disc P7 - Dolby Vision', '\b(dv|dovi|dolby[ .]?v(ision)?)\b', 'Local tweak: Dolby Vision marker in the release title.');
INSERT INTO regular_expressions (name, pattern, description) VALUES ('DV Disc P7 - Not Hybrid', '\bhybrid(\b|\d)', 'Local tweak: hybrid releases are not plain disc Profile 7.');
INSERT INTO regular_expressions (name, pattern, description) VALUES ('DV Disc P7 - Not Hybrid Release Group', '-HYBRID', 'Local tweak: hybrid release group suffix.');
INSERT INTO regular_expressions (name, pattern, description) VALUES ('DV Disc P7 - Not Profile 8', '\b(p8|profile[ .]?8)\b', 'Local tweak: explicit Profile 8 marker (HDR10 base layer).');

INSERT INTO custom_formats (name, description) VALUES ('DV Disc (Profile 7)', 'Local tweak. Dual-layer disc Dolby Vision (Profile 7): Dolby Vision on a Bluray source, not hybrid, not marked Profile 8. Scored -999999 so it is rejected.');

INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('DV Disc (Profile 7)', 'P7 Dolby Vision', 'release_title', 'all', 0, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('DV Disc (Profile 7)', 'P7 Dolby Vision', 'DV Disc P7 - Dolby Vision');

INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('DV Disc (Profile 7)', 'P7 Bluray (Radarr)', 'source', 'radarr', 0, 1);
INSERT INTO condition_sources (custom_format_name, condition_name, source) VALUES ('DV Disc (Profile 7)', 'P7 Bluray (Radarr)', 'bluray');

INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('DV Disc (Profile 7)', 'P7 Bluray (Sonarr)', 'source', 'sonarr', 0, 0);
INSERT INTO condition_sources (custom_format_name, condition_name, source) VALUES ('DV Disc (Profile 7)', 'P7 Bluray (Sonarr)', 'bluray');

INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('DV Disc (Profile 7)', 'P7 Bluray Raw (Sonarr)', 'source', 'sonarr', 0, 0);
INSERT INTO condition_sources (custom_format_name, condition_name, source) VALUES ('DV Disc (Profile 7)', 'P7 Bluray Raw (Sonarr)', 'bluray_raw');

INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('DV Disc (Profile 7)', 'P7 Not Hybrid', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('DV Disc (Profile 7)', 'P7 Not Hybrid', 'DV Disc P7 - Not Hybrid');

INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('DV Disc (Profile 7)', 'P7 Not Hybrid Release Group', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('DV Disc (Profile 7)', 'P7 Not Hybrid Release Group', 'DV Disc P7 - Not Hybrid Release Group');

INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('DV Disc (Profile 7)', 'P7 Not Profile 8', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('DV Disc (Profile 7)', 'P7 Not Profile 8', 'DV Disc P7 - Not Profile 8');

-- R24: block Profile 7 on the Radarr anime profile (upstream has no Profile 7 block). No Sonarr anime row exists.
DELETE FROM quality_profile_custom_formats WHERE quality_profile_name = '[Anime] 1080p Radarr' AND custom_format_name = 'DV Disc (Profile 7)' AND arr_type = 'radarr';
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Radarr', 'DV Disc (Profile 7)', 'radarr', -999999);
