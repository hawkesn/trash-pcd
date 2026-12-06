-- Operator decision 2026-12-06 (rulings.md, anime movie size ceiling): in the Radarr anime profile block releases over
-- 15 GiB at 1080p and over 8 GiB at 720p (the 720p value is the agent's proportional call).
-- Local CFs, Radarr only. Sizes are bytes in the PCD; Profilarr converts to GB (bytes / 1073741824) for the Radarr
-- Size spec. Profilarr bug #1070: a size condition with only a minimum is sent as max 0 (Arr 400), so max is an explicit
-- 1000 GiB. Scored -999999 on the Radarr anime profile only. Runs after 1000, which creates the copy.

DELETE FROM quality_profile_custom_formats WHERE custom_format_name = 'Anime Oversize 1080p';
DELETE FROM condition_sizes WHERE custom_format_name = 'Anime Oversize 1080p';
DELETE FROM condition_resolutions WHERE custom_format_name = 'Anime Oversize 1080p';
DELETE FROM custom_format_conditions WHERE custom_format_name = 'Anime Oversize 1080p';
DELETE FROM custom_formats WHERE name = 'Anime Oversize 1080p';
INSERT INTO custom_formats (name, description) VALUES ('Anime Oversize 1080p', 'Local tweak. 1080p release over 15 GiB. Radarr only; scored -999999 on the Radarr anime profile.');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('Anime Oversize 1080p', 'Oversize 1080p resolution', 'resolution', 'radarr', 0, 1);
INSERT INTO condition_resolutions (custom_format_name, condition_name, resolution) VALUES ('Anime Oversize 1080p', 'Oversize 1080p resolution', '1080p');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('Anime Oversize 1080p', 'Oversize over 15 GiB', 'size', 'radarr', 0, 1);
INSERT INTO condition_sizes (custom_format_name, condition_name, min_bytes, max_bytes) VALUES ('Anime Oversize 1080p', 'Oversize over 15 GiB', 16106127360, 1073741824000);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Radarr', 'Anime Oversize 1080p', 'radarr', -999999);

DELETE FROM quality_profile_custom_formats WHERE custom_format_name = 'Anime Oversize 720p';
DELETE FROM condition_sizes WHERE custom_format_name = 'Anime Oversize 720p';
DELETE FROM condition_resolutions WHERE custom_format_name = 'Anime Oversize 720p';
DELETE FROM custom_format_conditions WHERE custom_format_name = 'Anime Oversize 720p';
DELETE FROM custom_formats WHERE name = 'Anime Oversize 720p';
INSERT INTO custom_formats (name, description) VALUES ('Anime Oversize 720p', 'Local tweak. 720p release over 8 GiB. Radarr only; scored -999999 on the Radarr anime profile.');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('Anime Oversize 720p', 'Oversize 720p resolution', 'resolution', 'radarr', 0, 1);
INSERT INTO condition_resolutions (custom_format_name, condition_name, resolution) VALUES ('Anime Oversize 720p', 'Oversize 720p resolution', '720p');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('Anime Oversize 720p', 'Oversize over 8 GiB', 'size', 'radarr', 0, 1);
INSERT INTO condition_sizes (custom_format_name, condition_name, min_bytes, max_bytes) VALUES ('Anime Oversize 720p', 'Oversize over 8 GiB', 8589934592, 1073741824000);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Radarr', 'Anime Oversize 720p', 'radarr', -999999);
