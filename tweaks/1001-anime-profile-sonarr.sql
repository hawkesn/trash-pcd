-- Carry-over rows S26 (untick Remux), S28 (min score 0, cutoff score 3000, cutoff quality WEB 1080p, allowed SDTV/DVD/WEB 480p/Bluray-480p/Bluray-576p/WEB 720p/Bluray-720p/WEB 1080p).
-- Local copy of the upstream anime profile '[Anime] Remux-1080p' for Sonarr only. The upstream profile is one
-- profile for both apps, but our Sonarr anime settings differ (min score 0, cutoff score 3000), so a
-- copy is needed. The copy is rebuilt from the upstream profile each compile, so upstream CF score changes flow through.
-- Qualities: the 'Remux 1080p' group (Bluray-1080p + Remux-1080p) is replaced by a disabled Remux-1080p and
-- Bluray-1080p joins the 'WEB 1080p' group, which becomes the upgrade cutoff. This matches the live profile.
-- Scores copied: arr_type 'all' and 'sonarr' only.

DELETE FROM quality_profile_custom_formats WHERE quality_profile_name = '[Anime] 1080p Sonarr';
DELETE FROM quality_profile_qualities WHERE quality_profile_name = '[Anime] 1080p Sonarr';
DELETE FROM quality_group_members WHERE quality_profile_name = '[Anime] 1080p Sonarr';
DELETE FROM quality_groups WHERE quality_profile_name = '[Anime] 1080p Sonarr';
DELETE FROM quality_profile_languages WHERE quality_profile_name = '[Anime] 1080p Sonarr';
DELETE FROM quality_profiles WHERE name = '[Anime] 1080p Sonarr';

INSERT INTO quality_profiles (name, description, upgrades_allowed, minimum_custom_format_score, upgrade_until_score, upgrade_score_increment)
SELECT '[Anime] 1080p Sonarr', 'Local copy of [Anime] Remux-1080p for Sonarr: no Remux, min score 0, cutoff score 3000.', upgrades_allowed, 0, 3000, upgrade_score_increment
FROM quality_profiles WHERE name = '[Anime] Remux-1080p';

INSERT INTO quality_profile_languages (quality_profile_name, language_name, type)
SELECT '[Anime] 1080p Sonarr', language_name, type FROM quality_profile_languages WHERE quality_profile_name = '[Anime] Remux-1080p';

INSERT INTO quality_groups (quality_profile_name, name)
SELECT '[Anime] 1080p Sonarr', name FROM quality_groups WHERE quality_profile_name = '[Anime] Remux-1080p' AND name <> 'Remux 1080p';

INSERT INTO quality_group_members (quality_profile_name, quality_group_name, quality_name)
SELECT '[Anime] 1080p Sonarr', quality_group_name, quality_name FROM quality_group_members WHERE quality_profile_name = '[Anime] Remux-1080p' AND quality_group_name <> 'Remux 1080p';
INSERT INTO quality_group_members (quality_profile_name, quality_group_name, quality_name) VALUES ('[Anime] 1080p Sonarr', 'WEB 1080p', 'Bluray-1080p');

INSERT INTO quality_profile_qualities (quality_profile_name, quality_name, quality_group_name, position, enabled, upgrade_until)
SELECT '[Anime] 1080p Sonarr', quality_name, quality_group_name, position, enabled, 0 FROM quality_profile_qualities
WHERE quality_profile_name = '[Anime] Remux-1080p' AND (quality_group_name IS NULL OR quality_group_name <> 'Remux 1080p');
INSERT INTO quality_profile_qualities (quality_profile_name, quality_name, quality_group_name, position, enabled, upgrade_until) VALUES ('[Anime] 1080p Sonarr', 'Remux-1080p', NULL, 0, 0, 0);
UPDATE quality_profile_qualities SET upgrade_until = 1 WHERE quality_profile_name = '[Anime] 1080p Sonarr' AND quality_group_name = 'WEB 1080p';

INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[Anime] 1080p Sonarr', custom_format_name, arr_type, score FROM quality_profile_custom_formats
WHERE quality_profile_name = '[Anime] Remux-1080p' AND arr_type IN ('all', 'sonarr');

-- S26: Remux Tier 01/02 set to 0 (qualities are excluded).
UPDATE quality_profile_custom_formats SET score = 0 WHERE quality_profile_name = '[Anime] 1080p Sonarr' AND custom_format_name IN ('Remux Tier 01', 'Remux Tier 02') AND arr_type = 'sonarr';
