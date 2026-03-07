-- =====================================================
-- Supabase Storage Configuration for Catch Photos
-- =====================================================
-- This script sets up the catch-photos storage bucket
-- with Row Level Security (RLS) policies
-- =====================================================

-- Create the catch-photos bucket
-- Note: This must be done via Supabase Dashboard or API
-- The bucket configuration is:
-- - Name: catch-photos
-- - Public: false (requires authentication)
-- - File size limit: 5MB
-- - Allowed MIME types: image/jpeg, image/png, image/webp

-- =====================================================
-- Storage Policies for catch-photos bucket
-- =====================================================

-- Policy 1: Allow authenticated users to upload their own photos
-- File path format: {user_id}/{catch_id}/{filename}
CREATE POLICY "Users can upload their own catch photos"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'catch-photos' AND
  (storage.foldername(name))[1] = auth.uid()::text
);

-- Policy 2: Allow users to read their own photos
CREATE POLICY "Users can view their own catch photos"
ON storage.objects
FOR SELECT
TO authenticated
USING (
  bucket_id = 'catch-photos' AND
  (storage.foldername(name))[1] = auth.uid()::text
);

-- Policy 3: Allow users to delete their own photos
CREATE POLICY "Users can delete their own catch photos"
ON storage.objects
FOR DELETE
TO authenticated
USING (
  bucket_id = 'catch-photos' AND
  (storage.foldername(name))[1] = auth.uid()::text
);

-- Policy 4: Allow users to update their own photos
CREATE POLICY "Users can update their own catch photos"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
  bucket_id = 'catch-photos' AND
  (storage.foldername(name))[1] = auth.uid()::text
)
WITH CHECK (
  bucket_id = 'catch-photos' AND
  (storage.foldername(name))[1] = auth.uid()::text
);

-- =====================================================
-- Helper Functions
-- =====================================================

-- Function to generate signed URL for a photo
-- Usage: SELECT get_catch_photo_url('user_id/catch_id/photo.jpg', 3600);
CREATE OR REPLACE FUNCTION get_catch_photo_url(
  photo_path TEXT,
  expires_in INTEGER DEFAULT 3600
)
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  signed_url TEXT;
BEGIN
  -- Generate signed URL using Supabase storage
  -- Note: This is a placeholder - actual implementation depends on your setup
  -- In practice, you'll generate signed URLs from your application code
  RETURN format(
    'https://pdtmukcdndsbzxlwhxcy.supabase.co/storage/v1/object/sign/catch-photos/%s?token=PLACEHOLDER',
    photo_path
  );
END;
$$;

-- =====================================================
-- Update CatchLogs table to support photo URLs
-- =====================================================

-- Add photo_url column if it doesn't exist
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'catch_logs' AND column_name = 'photo_url'
  ) THEN
    ALTER TABLE catch_logs ADD COLUMN photo_url TEXT;
    COMMENT ON COLUMN catch_logs.photo_url IS 'Storage path to catch photo (e.g., user_id/catch_id/photo.jpg)';
  END IF;
END $$;

-- Add photo_urls array column for multiple photos
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'catch_logs' AND column_name = 'photo_urls'
  ) THEN
    ALTER TABLE catch_logs ADD COLUMN photo_urls TEXT[] DEFAULT ARRAY[]::TEXT[];
    COMMENT ON COLUMN catch_logs.photo_urls IS 'Array of storage paths for multiple catch photos';
  END IF;
END $$;

-- =====================================================
-- Trigger to clean up storage when catch log is deleted
-- =====================================================

CREATE OR REPLACE FUNCTION delete_catch_photos()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Delete associated photos from storage
  -- Note: This requires the storage.delete function
  -- You may need to implement this via application code instead
  
  -- Log the deletion for debugging
  RAISE NOTICE 'Catch log % deleted, photos should be cleaned up: %', OLD.id, OLD.photo_urls;
  
  RETURN OLD;
END;
$$;

-- Create trigger
DROP TRIGGER IF EXISTS cleanup_catch_photos ON catch_logs;
CREATE TRIGGER cleanup_catch_photos
  BEFORE DELETE ON catch_logs
  FOR EACH ROW
  EXECUTE FUNCTION delete_catch_photos();

-- =====================================================
-- Indexes for performance
-- =====================================================

-- Index on photo_url for faster lookups
CREATE INDEX IF NOT EXISTS idx_catch_logs_photo_url 
ON catch_logs(photo_url) 
WHERE photo_url IS NOT NULL;

-- Index on photo_urls for array searches
CREATE INDEX IF NOT EXISTS idx_catch_logs_photo_urls 
ON catch_logs USING GIN(photo_urls) 
WHERE photo_urls IS NOT NULL AND array_length(photo_urls, 1) > 0;

-- =====================================================
-- Grant permissions
-- =====================================================

-- Grant execute permission on helper function
GRANT EXECUTE ON FUNCTION get_catch_photo_url(TEXT, INTEGER) TO authenticated;

-- =====================================================
-- Verification Queries
-- =====================================================

-- Check if policies exist
-- SELECT * FROM pg_policies WHERE tablename = 'objects' AND schemaname = 'storage';

-- Check catch_logs columns
-- SELECT column_name, data_type, column_default 
-- FROM information_schema.columns 
-- WHERE table_name = 'catch_logs' AND column_name IN ('photo_url', 'photo_urls');
