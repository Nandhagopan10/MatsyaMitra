-- Test Data for MatsyaMitra Database Schema
-- This script inserts sample data to verify schema functionality
-- Created: 2026-02-15

-- ============================================================================
-- SAMPLE ZONES
-- ============================================================================

INSERT INTO zones (id, latitude, longitude, grid_label) VALUES
    ('a1b2c3d4-e5f6-4a5b-8c9d-0e1f2a3b4c5d', 13.0827, 80.2707, 'Chennai Coast A1'),
    ('b2c3d4e5-f6a7-5b6c-9d0e-1f2a3b4c5d6e', 13.1500, 80.3200, 'Chennai Coast A2'),
    ('c3d4e5f6-a7b8-6c7d-0e1f-2a3b4c5d6e7f', 11.9139, 79.8145, 'Pondicherry Zone B1'),
    ('d4e5f6a7-b8c9-7d8e-1f2a-3b4c5d6e7f8a', 8.0883, 77.5385, 'Kanyakumari Zone C1');

-- ============================================================================
-- SAMPLE PREDICTIONS
-- ============================================================================

INSERT INTO predictions (zone_id, date, availability_level, probability_score, sst, wind_speed, pressure, tide, moon_phase) VALUES
    -- Chennai Coast A1 predictions
    ('a1b2c3d4-e5f6-4a5b-8c9d-0e1f2a3b4c5d', '2026-02-15', 'High', 0.85, 28.5, 12.3, 1013.2, 1.2, 'Waxing Gibbous'),
    ('a1b2c3d4-e5f6-4a5b-8c9d-0e1f2a3b4c5d', '2026-02-16', 'Medium', 0.65, 29.1, 15.7, 1012.8, 0.8, 'Full Moon'),
    ('a1b2c3d4-e5f6-4a5b-8c9d-0e1f2a3b4c5d', '2026-02-17', 'Low', 0.35, 30.2, 18.5, 1011.5, 0.3, 'Waning Gibbous'),
    
    -- Chennai Coast A2 predictions
    ('b2c3d4e5-f6a7-5b6c-9d0e-1f2a3b4c5d6e', '2026-02-15', 'Medium', 0.72, 28.8, 13.1, 1013.0, 1.1, 'Waxing Gibbous'),
    ('b2c3d4e5-f6a7-5b6c-9d0e-1f2a3b4c5d6e', '2026-02-16', 'High', 0.88, 28.3, 11.5, 1013.5, 1.5, 'Full Moon'),
    
    -- Pondicherry Zone B1 predictions
    ('c3d4e5f6-a7b8-6c7d-0e1f-2a3b4c5d6e7f', '2026-02-15', 'High', 0.91, 27.9, 10.2, 1014.1, 1.8, 'Waxing Gibbous'),
    
    -- Kanyakumari Zone C1 predictions
    ('d4e5f6a7-b8c9-7d8e-1f2a-3b4c5d6e7f8a', '2026-02-15', 'Medium', 0.68, 29.5, 14.8, 1012.3, 0.9, 'Waxing Gibbous');

-- ============================================================================
-- NOTE: User-specific data (users, catch_logs, feedback) should be created
-- through your application after user authentication, not directly in SQL
-- ============================================================================

-- The following are examples of what the data would look like:
-- These are commented out because they require actual auth.users records

/*
-- Example: Sample Users (requires auth.users to exist first)
INSERT INTO users (id, name, language, boat_type) VALUES
    ('user-uuid-1', 'Ravi Kumar', 'ta', 'Traditional Boat'),
    ('user-uuid-2', 'Arjun Patel', 'en', 'Motorized Boat');

-- Example: Sample Catch Logs
INSERT INTO catch_logs (user_id, zone_id, species, weight, bait, depth, latitude, longitude, timestamp) VALUES
    ('user-uuid-1', 'a1b2c3d4-e5f6-4a5b-8c9d-0e1f2a3b4c5d', 'Mackerel', 2.5, 'Shrimp', 15.0, 13.0850, 80.2750, '2026-02-14 06:30:00+05:30'),
    ('user-uuid-1', 'a1b2c3d4-e5f6-4a5b-8c9d-0e1f2a3b4c5d', 'Sardine', 1.8, 'Artificial Lure', 10.0, 13.0820, 80.2720, '2026-02-14 07:15:00+05:30'),
    ('user-uuid-2', 'b2c3d4e5-f6a7-5b6c-9d0e-1f2a3b4c5d6e', 'Tuna', 8.5, 'Live Bait', 25.0, 13.1520, 80.3210, '2026-02-13 05:45:00+05:30');

-- Example: Sample Feedback
INSERT INTO feedback (user_id, zone_id, feedback_type) VALUES
    ('user-uuid-1', 'a1b2c3d4-e5f6-4a5b-8c9d-0e1f2a3b4c5d', 'Good'),
    ('user-uuid-2', 'b2c3d4e5-f6a7-5b6c-9d0e-1f2a3b4c5d6e', 'Average');
*/
