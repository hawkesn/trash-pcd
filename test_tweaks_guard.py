import tempfile
import unittest
from pathlib import Path

import tweaks_guard as g

TWEAK = (
    "-- sets one score\n"
    "UPDATE quality_profile_custom_formats SET score = 5 WHERE quality_profile_name = '1080p Efficient' "
    "AND custom_format_name = 'Dolby Vision' AND arr_type = 'radarr';\n"
    "DELETE FROM quality_profile_languages WHERE quality_profile_name = '1080p Efficient';\n"
)
# touching: re-scores the CF a tweak sets
TOUCHING = ("UPDATE quality_profile_custom_formats SET score = 4000\n"
            "  WHERE quality_profile_name = '1080p Efficient' AND custom_format_name = 'Dolby Vision';\n")
# non-touching: adds an unrelated CF to the tweaked profile, and edits an unrelated CF
NON_TOUCHING = (
    "INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)\n"
    "  VALUES ('1080p Efficient', 'WTV', 'all', -999999);\n"
    "UPDATE regular_expressions SET pattern = 'x' WHERE name = 'WTV';\n"
)


class T(unittest.TestCase):
    def test_touching_op_is_reported(self):
        r = g.check([TWEAK], {"441.touch.sql": TOUCHING})
        self.assertEqual([e for e, _ in r["441.touch.sql"]], ["Dolby Vision"])

    def test_non_touching_op_passes_even_though_it_names_the_tweaked_profile(self):
        self.assertEqual(g.check([TWEAK], {"442.other.sql": NON_TOUCHING}), {})

    def test_tweaked_cf_on_a_profile_the_tweaks_do_not_name_passes(self):
        op = "INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) SELECT 'SQP-5', 'Dolby Vision', 'radarr', -10000 WHERE 1;\n"
        self.assertEqual(g.check([TWEAK], {"444.other-profile.sql": op}), {})

    def test_profile_level_statement_on_tweaked_profile_is_reported(self):
        op = "UPDATE quality_profiles SET minimum_custom_format_score = 1 WHERE name = '1080p Efficient';\n"
        r = g.check([TWEAK], {"443.profile.sql": op})
        self.assertEqual([e for e, _ in r["443.profile.sql"]], ["1080p Efficient"])

    def test_schema_words_are_not_entities(self):
        self.assertEqual(g.entities([TWEAK]), {"1080p Efficient", "Dolby Vision"})

    def test_comments_and_quoted_semicolons(self):
        sql = "-- 'Dolby Vision' in a comment;\nINSERT INTO tags (name) VALUES ('a;b');\n"
        self.assertEqual(g.split_statements(sql), ["INSERT INTO tags (name) VALUES ('a;b')"])

    def test_quality_definition_ops_touch_the_size_tweak(self):
        tweak = ("UPDATE radarr_quality_definitions SET min_size = 0, max_size = 90, preferred_size = 65 "
                 "WHERE name = 'Radarr' AND quality_name = 'WEBDL-1080p';\n")
        # modelled on upstream op 21 (rename of the quality-definition sets)
        op21 = ("delete from \"radarr_quality_definitions\" where \"name\" = 'Radarr' and \"quality_name\" = 'BR-DISK' "
                "and \"min_size\" = 0 and \"max_size\" = 0 and \"preferred_size\" = 1990;\n")
        other = "delete from \"radarr_quality_definitions\" where \"name\" = 'Movie' and \"quality_name\" = 'BR-DISK';\n"
        sonarr = "delete from \"sonarr_quality_definitions\" where \"name\" = 'Radarr';\n"
        r = g.check([tweak], {"21.rename.sql": op21, "22.other.sql": other, "23.sonarr.sql": sonarr})
        self.assertEqual(list(r), ["21.rename.sql"])

    def test_uncensored_tweak_entity_is_touched(self):
        tweak = ("INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) "
                 "VALUES ('[Anime] 1080p Sonarr', 'Uncensored', 'sonarr', 2000);\n")
        self.assertIn("Uncensored", g.entities([tweak]))
        touch = ("UPDATE custom_format_conditions SET negate = 1 WHERE custom_format_name = 'Uncensored' "
                 "AND name = 'Uncut';\n")
        other = "UPDATE custom_format_conditions SET negate = 1 WHERE custom_format_name = 'Uncut Extra' AND name = 'x';\n"
        r = g.check([tweak], {"1.touch.sql": touch, "2.other.sql": other})
        self.assertEqual(list(r), ["1.touch.sql"])

    def test_tweak_name_without_a_dot_after_the_number_fails(self):
        d = Path(tempfile.mkdtemp())
        (d / "tweaks").mkdir()
        (d / "tweaks" / "1000-x.sql").write_text(TWEAK)
        (d / "ops").mkdir()
        self.assertEqual(g.main(["--tweaks", str(d / "tweaks"), "--ops", str(d / "ops")]), 1)

    def test_profile_setting_tweak_touches_ops_on_that_profile_row(self):
        tweak = "UPDATE quality_profiles SET minimum_custom_format_score = 0 WHERE name IN ('1080p Efficient', '2160p Efficient');\n"
        touch = "update \"quality_profiles\" set \"minimum_custom_format_score\" = 1 where \"name\" = '2160p Efficient';\n"
        other = "update \"quality_profiles\" set \"minimum_custom_format_score\" = 1 where \"name\" = '720p Quality';\n"
        r = g.check([tweak], {"82.touch.sql": touch, "83.other.sql": other})
        self.assertEqual(list(r), ["82.touch.sql"])

    def test_in_list_with_parenthesis_inside_a_quoted_name(self):
        tweak = ("UPDATE quality_profile_custom_formats SET score = -5 WHERE quality_profile_name IN ('P (x)', 'B') "
                 "AND custom_format_name IN ('Dolby Vision (Without Fallback)', 'Other');\n")
        self.assertEqual(g.tweak_profiles([tweak]), {"P (x)", "B"})
        op = "UPDATE quality_profile_custom_formats SET score = 1 WHERE quality_profile_name = 'B' AND custom_format_name = 'Other';\n"
        self.assertEqual(list(g.check([tweak], {"9.x.sql": op})), ["9.x.sql"])
        op2 = "UPDATE quality_profile_custom_formats SET score = 1 WHERE quality_profile_name = 'B' AND custom_format_name = 'Dolby Vision (Without Fallback)';\n"
        self.assertEqual(list(g.check([tweak], {"9.y.sql": op2})), ["9.y.sql"])

    def test_renamed_clash_cfs_are_touched(self):
        tweak = ("UPDATE custom_formats SET name = '3D (TRaSH)' WHERE name = '3D';\n"
                 "UPDATE custom_formats SET name = 'CRiT (TRaSH)' WHERE name = 'CRiT';\n")
        self.assertEqual(g.entities([tweak]), {"3D", "3D (TRaSH)", "CRiT", "CRiT (TRaSH)"})
        touch = "UPDATE custom_format_conditions SET negate = 0 WHERE custom_format_name = 'CRiT' AND name = 'CRiT Regex';\n"
        other = "UPDATE custom_format_conditions SET negate = 0 WHERE custom_format_name = 'CRIT' AND name = 'x';\n"
        self.assertEqual(list(g.check([tweak], {"1.touch.sql": touch, "2.other.sql": other})), ["1.touch.sql"])

    def test_size_ceiling_cfs_are_entities(self):
        tweak = ("INSERT INTO custom_formats (name, description) VALUES ('Anime Oversize 1080p', 'Local tweak. long text');\n"
                 "INSERT INTO condition_sizes (custom_format_name, condition_name, min_bytes, max_bytes) VALUES ('Anime Oversize 1080p', 'Oversize over 15 GiB', 16106127360, 1073741824000);\n")
        self.assertIn("Anime Oversize 1080p", g.entities([tweak]))
        touch = "UPDATE custom_format_conditions SET negate = 1 WHERE custom_format_name = 'Anime Oversize 1080p' AND name = 'x';\n"
        self.assertEqual(list(g.check([tweak], {"7.touch.sql": touch})), ["7.touch.sql"])

    def test_generic_block_rescore_touches_ops_on_both_profiles(self):
        tweak = ("UPDATE quality_profile_custom_formats SET score = -10000000 WHERE quality_profile_name IN "
                 "('1080p Efficient', '2160p Efficient') AND score <= -999999;\n")
        self.assertEqual(g.entities([tweak]), {"1080p Efficient", "2160p Efficient"})
        op = "update \"quality_profiles\" set \"minimum_custom_format_score\" = 1 where \"name\" = '2160p Efficient';\n"
        self.assertEqual(list(g.check([tweak], {"82.x.sql": op})), ["82.x.sql"])

    def test_anime_surround_bonus_cfs_are_touched(self):
        tweak = ("INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score) "
                 "VALUES ('[Anime] 1080p Radarr', '5.1 Surround', 'radarr', 20000);\n")
        self.assertEqual(g.entities([tweak]), {"[Anime] 1080p Radarr", "5.1 Surround"})
        touch = "UPDATE custom_format_conditions SET negate = 0 WHERE custom_format_name = '5.1 Surround' AND name = 'x';\n"
        other = "UPDATE custom_format_conditions SET negate = 0 WHERE custom_format_name = '2.0 Stereo' AND name = 'x';\n"
        self.assertEqual(list(g.check([tweak], {"1.t.sql": touch, "2.o.sql": other})), ["1.t.sql"])

    def test_cli_exit_codes(self):
        d = Path(tempfile.mkdtemp())
        (d / "tweaks").mkdir()
        (d / "tweaks" / "1000.x.sql").write_text(TWEAK)
        for name, text, code in (("touch", TOUCHING, 1), ("other", NON_TOUCHING, 0)):
            ops = d / name
            ops.mkdir()
            (ops / "441.x.sql").write_text(text)
            self.assertEqual(g.main(["--tweaks", str(d / "tweaks"), "--ops", str(ops)]), code)


if __name__ == "__main__":
    unittest.main()
