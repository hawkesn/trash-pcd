-- Cross-database CF name clash (task 9 stage A, sync job 71): hawkesn/dictionarry-db defines `3D` and `CRIT`;
-- hawkesn/trash-pcd defines `3D` and `CRiT` (the same names to Radarr, which compares names case-insensitively).
-- Renaming trash's CFs keeps the two sets apart (name-clash.md suggested the " (TRaSH)" suffix). Foreign keys
-- are ON UPDATE CASCADE, so conditions, patterns, tags and profile scores follow the new name.
UPDATE custom_formats SET name = '3D (TRaSH)' WHERE name = '3D';
UPDATE custom_formats SET name = 'CRiT (TRaSH)' WHERE name = 'CRiT';
