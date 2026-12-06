-- Carry-over row S27: Anime Dual Audio +400 on the Sonarr anime profile.

DELETE FROM quality_profile_custom_formats WHERE quality_profile_name = '[Anime] 1080p Sonarr' AND custom_format_name = 'Anime Dual Audio' AND arr_type = 'sonarr';
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Sonarr', 'Anime Dual Audio', 'sonarr', 400);
