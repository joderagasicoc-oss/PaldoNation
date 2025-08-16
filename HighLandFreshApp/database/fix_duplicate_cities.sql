-- Fix duplicate cities in Highland Fresh database
-- This script removes duplicate city entries that were added on 2025-08-11

-- First, let's see what duplicates we have
-- SELECT city_name, region, COUNT(*) as count_duplicates 
-- FROM cities 
-- GROUP BY city_name, region 
-- HAVING COUNT(*) > 1;

-- Remove the duplicate entries (IDs 101-125) that were added on 2025-08-11
DELETE FROM cities 
WHERE city_id BETWEEN 101 AND 125 
AND created_at = '2025-08-11 14:19:38';

-- Verify the cleanup - this should show no duplicates
SELECT city_name, region, COUNT(*) as count_duplicates 
FROM cities 
GROUP BY city_name, region 
HAVING COUNT(*) > 1;

-- Show remaining cities to confirm
SELECT city_id, city_name, region, created_at 
FROM cities 
WHERE is_active = 1 
ORDER BY city_name;
