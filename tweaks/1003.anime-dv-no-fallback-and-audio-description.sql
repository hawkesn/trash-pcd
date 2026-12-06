-- Carry-over rows R24 (Radarr: DV (w/o HDR fallback), WiTH AD) and S2 (Sonarr: DV (w/o HDR fallback)).
-- Upstream trash-pcd does not score these CFs on the anime profile, so the tweak adds them. Value -10000
-- (TRaSH default; same as the Sonarr S2 row; Radarr's old -20000 was only for Profile 5 files already on disk).
-- Anime profile min score is 100 (Radarr) / 0 (Sonarr), so -10000 rejects.

DELETE FROM quality_profile_custom_formats WHERE quality_profile_name = '[Anime] 1080p Radarr' AND custom_format_name = 'DV (w/o HDR fallback)' AND arr_type = 'radarr';
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Radarr', 'DV (w/o HDR fallback)', 'radarr', -10000);
DELETE FROM quality_profile_custom_formats WHERE quality_profile_name = '[Anime] 1080p Radarr' AND custom_format_name = 'WiTH AD' AND arr_type = 'radarr';
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Radarr', 'WiTH AD', 'radarr', -10000);
DELETE FROM quality_profile_custom_formats WHERE quality_profile_name = '[Anime] 1080p Sonarr' AND custom_format_name = 'DV (w/o HDR fallback)' AND arr_type = 'sonarr';
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) VALUES ('[Anime] 1080p Sonarr', 'DV (w/o HDR fallback)', 'sonarr', -10000);
