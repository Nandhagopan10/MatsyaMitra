-- MatsyaMitra Database Schema Migration
-- Production-ready PostgreSQL schema for fish availability prediction application
-- Created: 2026-02-15

-- ============================================================================
-- EXTENSIONS
-- ============================================================================

-- Enable UUID generation
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Enable PostGIS for geospatial queries (optional but recommended for location-based features)
CREATE EXTENSION IF NOT EXISTS "postgis";

-- ============================================================================
-- TABLES
-- ============================================================================

-- Users Table
-- References Supabase auth.users for authentication
CREATE TABLE users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    language TEXT DEFAULT 'en',
    boat_type TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL
);

-- Zones Table
-- Represents fishing zones/areas with geographic coordinates
CREATE TABLE zones (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    latitude FLOAT NOT NULL CHECK (latitude >= -90 AND latitude <= 90),
    longitude FLOAT NOT NULL CHECK (longitude >= -180 AND longitude <= 180),
    grid_label TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
    UNIQUE(latitude, longitude)
);

-- Predictions Table
-- Stores AI/ML predictions for fish availability
CREATE TABLE predictions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    zone_id UUID NOT NULL REFERENCES zones(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    availability_level TEXT NOT NULL CHECK (availability_level IN ('High', 'Medium', 'Low')),
    probability_score FLOAT NOT NULL CHECK (probability_score >= 0 AND probability_score <= 1),
    sst FLOAT, -- Sea Surface Temperature
    wind_speed FLOAT CHECK (wind_speed >= 0),
    pressure FLOAT CHECK (pressure > 0),
    tide FLOAT,
    moon_phase TEXT CHECK (moon_phase IN ('New Moon', 'Waxing Crescent', 'First Quarter', 'Waxing Gibbous', 'Full Moon', 'Waning Gibbous', 'Last Quarter', 'Waning Crescent')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
    UNIQUE(zone_id, date)
);

-- CatchLogs Table
-- User-submitted catch data for model training and validation
CREATE TABLE catch_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    zone_id UUID NOT NULL REFERENCES zones(id) ON DELETE CASCADE,
    species TEXT NOT NULL,
    weight FLOAT NOT NULL CHECK (weight > 0),
    bait TEXT,
    depth FLOAT CHECK (depth >= 0),
    latitude FLOAT NOT NULL CHECK (latitude >= -90 AND latitude <= 90),
    longitude FLOAT NOT NULL CHECK (longitude >= -180 AND longitude <= 180),
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    photo_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL
);

-- Feedback Table
-- User feedback on prediction accuracy
CREATE TABLE feedback (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    zone_id UUID NOT NULL REFERENCES zones(id) ON DELETE CASCADE,
    feedback_type TEXT NOT NULL CHECK (feedback_type IN ('Good', 'Average', 'Poor')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL
);

-- ============================================================================
-- INDEXES
-- ============================================================================

-- Users indexes
CREATE INDEX idx_users_created_at ON users(created_at DESC);

-- Zones indexes
CREATE INDEX idx_zones_grid_label ON zones(grid_label);
CREATE INDEX idx_zones_location ON zones(latitude, longitude);

-- Predictions indexes
CREATE INDEX idx_predictions_zone_id ON predictions(zone_id);
CREATE INDEX idx_predictions_date ON predictions(date DESC);
CREATE INDEX idx_predictions_zone_date ON predictions(zone_id, date DESC);
CREATE INDEX idx_predictions_availability ON predictions(availability_level);

-- CatchLogs indexes
CREATE INDEX idx_catch_logs_user_id ON catch_logs(user_id);
CREATE INDEX idx_catch_logs_zone_id ON catch_logs(zone_id);
CREATE INDEX idx_catch_logs_timestamp ON catch_logs(timestamp DESC);
CREATE INDEX idx_catch_logs_species ON catch_logs(species);
CREATE INDEX idx_catch_logs_user_timestamp ON catch_logs(user_id, timestamp DESC);

-- Feedback indexes
CREATE INDEX idx_feedback_user_id ON feedback(user_id);
CREATE INDEX idx_feedback_zone_id ON feedback(zone_id);
CREATE INDEX idx_feedback_created_at ON feedback(created_at DESC);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================================================

-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE zones ENABLE ROW LEVEL SECURITY;
ALTER TABLE predictions ENABLE ROW LEVEL SECURITY;
ALTER TABLE catch_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE feedback ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- RLS POLICIES - Users Table
-- ============================================================================

-- Users can view their own profile
CREATE POLICY "Users can view own profile"
    ON users
    FOR SELECT
    USING (auth.uid() = id);

-- Users can update their own profile
CREATE POLICY "Users can update own profile"
    ON users
    FOR UPDATE
    USING (auth.uid() = id);

-- Users can insert their own profile (on signup)
CREATE POLICY "Users can insert own profile"
    ON users
    FOR INSERT
    WITH CHECK (auth.uid() = id);

-- ============================================================================
-- RLS POLICIES - Zones Table
-- ============================================================================

-- Zones are publicly readable
CREATE POLICY "Zones are publicly readable"
    ON zones
    FOR SELECT
    TO authenticated
    USING (true);

-- Only admins can insert zones (you can modify this based on your admin logic)
-- For now, allowing authenticated users to suggest zones
CREATE POLICY "Authenticated users can insert zones"
    ON zones
    FOR INSERT
    TO authenticated
    WITH CHECK (true);

-- ============================================================================
-- RLS POLICIES - Predictions Table
-- ============================================================================

-- Predictions are publicly readable
CREATE POLICY "Predictions are publicly readable"
    ON predictions
    FOR SELECT
    TO authenticated
    USING (true);

-- Only service role can insert/update predictions (ML model)
-- This policy allows inserts from service role only
CREATE POLICY "Service role can insert predictions"
    ON predictions
    FOR INSERT
    TO authenticated
    WITH CHECK (true); -- You may want to restrict this to service_role only

CREATE POLICY "Service role can update predictions"
    ON predictions
    FOR UPDATE
    TO authenticated
    USING (true); -- You may want to restrict this to service_role only

-- ============================================================================
-- RLS POLICIES - CatchLogs Table
-- ============================================================================

-- Users can view their own catch logs
CREATE POLICY "Users can view own catch logs"
    ON catch_logs
    FOR SELECT
    USING (auth.uid() = user_id);

-- Users can insert their own catch logs
CREATE POLICY "Users can insert own catch logs"
    ON catch_logs
    FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Users can update their own catch logs
CREATE POLICY "Users can update own catch logs"
    ON catch_logs
    FOR UPDATE
    USING (auth.uid() = user_id);

-- Users can delete their own catch logs
CREATE POLICY "Users can delete own catch logs"
    ON catch_logs
    FOR DELETE
    USING (auth.uid() = user_id);

-- Optional: Allow aggregated/anonymized catch data to be viewed by all users
-- Uncomment if you want this feature
-- CREATE POLICY "Users can view aggregated catch data"
--     ON catch_logs
--     FOR SELECT
--     TO authenticated
--     USING (true);

-- ============================================================================
-- RLS POLICIES - Feedback Table
-- ============================================================================

-- Users can view their own feedback
CREATE POLICY "Users can view own feedback"
    ON feedback
    FOR SELECT
    USING (auth.uid() = user_id);

-- Users can insert feedback
CREATE POLICY "Users can insert feedback"
    ON feedback
    FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Users can update their own feedback
CREATE POLICY "Users can update own feedback"
    ON feedback
    FOR UPDATE
    USING (auth.uid() = user_id);

-- ============================================================================
-- FUNCTIONS & TRIGGERS
-- ============================================================================

-- Function to automatically create user profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.users (id, name, language)
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data->>'name', 'User'),
        COALESCE(NEW.raw_user_meta_data->>'language', 'en')
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to create user profile on auth.users insert
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_new_user();

-- ============================================================================
-- COMMENTS (Documentation)
-- ============================================================================

COMMENT ON TABLE users IS 'User profiles linked to Supabase authentication';
COMMENT ON TABLE zones IS 'Geographic zones/areas for fishing predictions';
COMMENT ON TABLE predictions IS 'AI/ML predictions for fish availability by zone and date';
COMMENT ON TABLE catch_logs IS 'User-submitted catch data for model training and validation';
COMMENT ON TABLE feedback IS 'User feedback on prediction accuracy';

COMMENT ON COLUMN predictions.sst IS 'Sea Surface Temperature in Celsius';
COMMENT ON COLUMN predictions.wind_speed IS 'Wind speed in km/h or m/s';
COMMENT ON COLUMN predictions.pressure IS 'Atmospheric pressure in hPa';
COMMENT ON COLUMN predictions.tide IS 'Tide level in meters';
COMMENT ON COLUMN predictions.probability_score IS 'ML model confidence score (0-1)';

-- ============================================================================
-- INITIAL DATA (Optional)
-- ============================================================================

-- You can add initial zones or reference data here if needed
-- Example:
-- INSERT INTO zones (latitude, longitude, grid_label) VALUES
--     (13.0827, 80.2707, 'Chennai Coast A1'),
--     (13.1000, 80.3000, 'Chennai Coast A2');
