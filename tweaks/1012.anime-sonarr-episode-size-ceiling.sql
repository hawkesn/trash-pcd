-- Tier-0 ruling 2026-12-11 (rulings.md, on the operator's "ask tier-0"): Sonarr anime per-episode size ceiling,
-- block releases over 4 GiB at 1080p and over 2 GiB at 720p (live anime files: 1080p p99 2.04 GiB, 720p p99 0.50).
-- Sonarr scores a release's Size on the WHOLE download (DownloadDecisionMaker passes Release.Size), so a plain size
-- condition would block normal season packs. Each CF therefore also requires release type single_episode: the ceiling
-- covers single-episode releases only; season and multi-episode packs fall to Sonarr's quality definitions.
-- Local CFs, Sonarr only, scored -999999 on [Anime] 1080p Sonarr only. Same shape as 1009 (explicit 1000 GiB max,
-- Profilarr bug #1070). On-disk files imported as single episodes are scored too: over-ceiling ones are unmonitored.

DELETE FROM quality_profile_custom_formats WHERE custom_format_name = 'Anime Episode Oversize 1080p';
DELETE FROM condition_sizes WHERE custom_format_name = 'Anime Episode Oversize 1080p';
DELETE FROM condition_resolutions WHERE custom_format_name = 'Anime Episode Oversize 1080p';
DELETE FROM condition_release_types WHERE custom_format_name = 'Anime Episode Oversize 1080p';
DELETE FROM custom_format_conditions WHERE custom_format_name = 'Anime Episode Oversize 1080p';
DELETE FROM custom_formats WHERE name = 'Anime Episode Oversize 1080p';
INSERT INTO custom_formats (name, description) VALUES ('Anime Episode Oversize 1080p', 'Local tweak. Single-episode 1080p release over 4 GiB. Sonarr only; scored -999999 on the Sonarr anime profile.');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('Anime Episode Oversize 1080p', 'Oversize 1080p resolution', 'resolution', 'sonarr', 0, 1);
INSERT INTO condition_resolutions (custom_format_name, condition_name, resolution) VALUES ('Anime Episode Oversize 1080p', 'Oversize 1080p resolution', '1080p');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('Anime Episode Oversize 1080p', 'Oversize over 4 GiB', 'size', 'sonarr', 0, 1);
INSERT INTO condition_sizes (custom_format_name, condition_name, min_bytes, max_bytes) VALUES ('Anime Episode Oversize 1080p', 'Oversize over 4 GiB', 4294967296, 1073741824000);
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('Anime Episode Oversize 1080p', 'Single-episode release', 'release_type', 'sonarr', 0, 1);
INSERT INTO condition_release_types (custom_format_name, condition_name, release_type) VALUES ('Anime Episode Oversize 1080p', 'Single-episode release', 'single_episode');
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Sonarr', 'Anime Episode Oversize 1080p', 'sonarr', -999999);

DELETE FROM quality_profile_custom_formats WHERE custom_format_name = 'Anime Episode Oversize 720p';
DELETE FROM condition_sizes WHERE custom_format_name = 'Anime Episode Oversize 720p';
DELETE FROM condition_resolutions WHERE custom_format_name = 'Anime Episode Oversize 720p';
DELETE FROM condition_release_types WHERE custom_format_name = 'Anime Episode Oversize 720p';
DELETE FROM custom_format_conditions WHERE custom_format_name = 'Anime Episode Oversize 720p';
DELETE FROM custom_formats WHERE name = 'Anime Episode Oversize 720p';
INSERT INTO custom_formats (name, description) VALUES ('Anime Episode Oversize 720p', 'Local tweak. Single-episode 720p release over 2 GiB. Sonarr only; scored -999999 on the Sonarr anime profile.');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('Anime Episode Oversize 720p', 'Oversize 720p resolution', 'resolution', 'sonarr', 0, 1);
INSERT INTO condition_resolutions (custom_format_name, condition_name, resolution) VALUES ('Anime Episode Oversize 720p', 'Oversize 720p resolution', '720p');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('Anime Episode Oversize 720p', 'Oversize over 2 GiB', 'size', 'sonarr', 0, 1);
INSERT INTO condition_sizes (custom_format_name, condition_name, min_bytes, max_bytes) VALUES ('Anime Episode Oversize 720p', 'Oversize over 2 GiB', 2147483648, 1073741824000);
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required) VALUES ('Anime Episode Oversize 720p', 'Single-episode release', 'release_type', 'sonarr', 0, 1);
INSERT INTO condition_release_types (custom_format_name, condition_name, release_type) VALUES ('Anime Episode Oversize 720p', 'Single-episode release', 'single_episode');
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Sonarr', 'Anime Episode Oversize 720p', 'sonarr', -999999);
