-- Test Queries for MatsyaMitra Database Schema
-- Run these queries to verify schema functionality
-- Created: 2026-02-15

-- ============================================================================
-- TEST 1: Verify all tables exist
-- ============================================================================

SELECT 
    table_name,
    table_type
FROM information_schema.tables
WHERE table_schema = 'public'
    AND table_name IN ('users', 'zones', 'predictions', 'catch_logs', 'feedback')
ORDER BY table_name;

-- Expected: Should return 5 rows with all table names

-- ============================================================================
-- TEST 2: Verify indexes exist
-- ============================================================================

SELECT 
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
    AND tablename IN ('users', 'zones', 'predictions', 'catch_logs', 'feedback')
ORDER BY tablename, indexname;

-- Expected: Should show all created indexes

-- ============================================================================
-- TEST 3: Verify RLS is enabled
-- ============================================================================

SELECT 
    schemaname,
    tablename,
    rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
    AND tablename IN ('users', 'zones', 'predictions', 'catch_logs', 'feedback')
ORDER BY tablename;

-- Expected: rowsecurity should be 't' (true) for all tables

-- ============================================================================
-- TEST 4: View RLS policies
-- ============================================================================

SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd,
    qual,
    with_check
FROM pg_policies
WHERE schemaname = 'public'
ORDER BY tablename, policyname;

-- Expected: Should show all RLS policies created

-- ============================================================================
-- TEST 5: Query zones (should work - publicly readable)
-- ============================================================================

SELECT 
    id,
    latitude,
    longitude,
    grid_label,
    created_at
FROM zones
ORDER BY grid_label;

-- Expected: Should return all zones

-- ============================================================================
-- TEST 6: Query predictions (should work - publicly readable)
-- ============================================================================

SELECT 
    p.id,
    z.grid_label,
    p.date,
    p.availability_level,
    p.probability_score,
    p.sst,
    p.wind_speed,
    p.moon_phase
FROM predictions p
JOIN zones z ON p.zone_id = z.id
ORDER BY p.date DESC, z.grid_label;

-- Expected: Should return all predictions with zone information

-- ============================================================================
-- TEST 7: Get high availability predictions
-- ============================================================================

SELECT 
    z.grid_label,
    p.date,
    p.availability_level,
    p.probability_score,
    p.sst,
    p.wind_speed
FROM predictions p
JOIN zones z ON p.zone_id = z.id
WHERE p.availability_level = 'High'
    AND p.date >= CURRENT_DATE
ORDER BY p.probability_score DESC, p.date;

-- Expected: Should return only 'High' availability predictions

-- ============================================================================
-- TEST 8: Get predictions for specific zone
-- ============================================================================

SELECT 
    date,
    availability_level,
    probability_score,
    sst,
    wind_speed,
    pressure,
    tide,
    moon_phase
FROM predictions
WHERE zone_id = (
    SELECT id FROM zones WHERE grid_label = 'Chennai Coast A1' LIMIT 1
)
ORDER BY date DESC;

-- Expected: Should return predictions for Chennai Coast A1

-- ============================================================================
-- TEST 9: Verify foreign key constraints
-- ============================================================================

SELECT
    tc.table_name,
    kcu.column_name,
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name,
    rc.delete_rule
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_name = kcu.constraint_name
    AND tc.table_schema = kcu.table_schema
JOIN information_schema.constraint_column_usage AS ccu
    ON ccu.constraint_name = tc.constraint_name
    AND ccu.table_schema = tc.table_schema
JOIN information_schema.referential_constraints AS rc
    ON rc.constraint_name = tc.constraint_name
WHERE tc.constraint_type = 'FOREIGN KEY'
    AND tc.table_schema = 'public'
ORDER BY tc.table_name, kcu.column_name;

-- Expected: Should show all foreign key relationships

-- ============================================================================
-- TEST 10: Verify check constraints
-- ============================================================================

SELECT
    tc.table_name,
    cc.check_clause
FROM information_schema.table_constraints tc
JOIN information_schema.check_constraints cc
    ON tc.constraint_name = cc.constraint_name
WHERE tc.table_schema = 'public'
    AND tc.constraint_type = 'CHECK'
ORDER BY tc.table_name;

-- Expected: Should show all check constraints (latitude, longitude, availability_level, etc.)

-- ============================================================================
-- TEST 11: Test prediction analytics
-- ============================================================================

-- Count predictions by availability level
SELECT 
    availability_level,
    COUNT(*) as prediction_count,
    AVG(probability_score) as avg_probability,
    MIN(probability_score) as min_probability,
    MAX(probability_score) as max_probability
FROM predictions
GROUP BY availability_level
ORDER BY 
    CASE availability_level
        WHEN 'High' THEN 1
        WHEN 'Medium' THEN 2
        WHEN 'Low' THEN 3
    END;

-- Expected: Should show statistics grouped by availability level

-- ============================================================================
-- TEST 12: Test zone-based analytics
-- ============================================================================

SELECT 
    z.grid_label,
    COUNT(p.id) as total_predictions,
    COUNT(CASE WHEN p.availability_level = 'High' THEN 1 END) as high_predictions,
    AVG(p.probability_score) as avg_probability
FROM zones z
LEFT JOIN predictions p ON z.id = p.zone_id
GROUP BY z.id, z.grid_label
ORDER BY total_predictions DESC;

-- Expected: Should show prediction statistics per zone

-- ============================================================================
-- TEST 13: Verify unique constraints
-- ============================================================================

SELECT
    tc.table_name,
    kcu.column_name
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
    AND tc.table_schema = kcu.table_schema
WHERE tc.constraint_type = 'UNIQUE'
    AND tc.table_schema = 'public'
ORDER BY tc.table_name, kcu.column_name;

-- Expected: Should show unique constraints on zones(latitude, longitude) and predictions(zone_id, date)

-- ============================================================================
-- TEST 14: Test date-based queries (performance test)
-- ============================================================================

EXPLAIN ANALYZE
SELECT 
    z.grid_label,
    p.date,
    p.availability_level,
    p.probability_score
FROM predictions p
JOIN zones z ON p.zone_id = z.id
WHERE p.date BETWEEN CURRENT_DATE AND CURRENT_DATE + INTERVAL '7 days'
ORDER BY p.date, z.grid_label;

-- Expected: Should use index on predictions(date) - check execution plan

-- ============================================================================
-- TEST 15: Verify triggers exist
-- ============================================================================

SELECT 
    trigger_name,
    event_manipulation,
    event_object_table,
    action_statement
FROM information_schema.triggers
WHERE trigger_schema = 'public' OR event_object_schema = 'auth'
ORDER BY event_object_table, trigger_name;

-- Expected: Should show the on_auth_user_created trigger
