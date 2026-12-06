-- Anime option B, companion: with a +20000 surround bonus the old -10000 blocks (AV1, LQ groups, Raws, DV without fallback,
-- Dubs Only, VOSTFR, WiTH AD) would let a blocked surround release through the minimum of 100. Every block at -10000 or
-- lower on the Radarr anime profile becomes -1000000 (generic WHERE, so blocks added later are caught on each compile).
-- Largest positive total: 20000 + 15370, so a block stays below 100 by a wide margin. Runs after every tweak that sets a block.
UPDATE quality_profile_custom_formats SET score = -1000000
WHERE quality_profile_name = '[Anime] 1080p Radarr' AND score <= -10000;
