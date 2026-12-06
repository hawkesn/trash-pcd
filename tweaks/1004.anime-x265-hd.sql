-- Carry-over row S12: x265 (HD) +500 on the Sonarr anime profile (ruling 3), so existing anime x265 files are not rescored down.

DELETE FROM quality_profile_custom_formats WHERE quality_profile_name = '[Anime] 1080p Sonarr' AND custom_format_name = 'x265 (HD)' AND arr_type = 'sonarr';
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Sonarr', 'x265 (HD)', 'sonarr', 500);
