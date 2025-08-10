-- EMERGENCY FIX: Storage policies for file uploads
-- Copy and run this immediately if you're getting RLS policy errors

-- First, create the buckets if they don't exist
INSERT INTO storage.buckets (id, name, public)
VALUES ('audio-recordings', 'audio-recordings', true)
ON CONFLICT (id) DO NOTHING;

INSERT INTO storage.buckets (id, name, public)
VALUES ('content-files', 'content-files', true)
ON CONFLICT (id) DO NOTHING;

-- Drop existing policies if they exist (to avoid conflicts)
DROP POLICY IF EXISTS "Users can upload own audio recordings" ON storage.objects;
DROP POLICY IF EXISTS "Users can read own audio recordings" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete own audio recordings" ON storage.objects;
DROP POLICY IF EXISTS "Users can upload own content files" ON storage.objects;
DROP POLICY IF EXISTS "Users can read own content files" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete own content files" ON storage.objects;

-- Create new policies for audio recordings
CREATE POLICY "Users can upload own audio recordings"
  ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'audio-recordings' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can read own audio recordings"
  ON storage.objects
  FOR SELECT
  TO authenticated
  USING (
    bucket_id = 'audio-recordings' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can delete own audio recordings"
  ON storage.objects
  FOR DELETE
  TO authenticated
  USING (
    bucket_id = 'audio-recordings' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Create new policies for content files
CREATE POLICY "Users can upload own content files"
  ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'content-files' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can read own content files"
  ON storage.objects
  FOR SELECT
  TO authenticated
  USING (
    bucket_id = 'content-files' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can delete own content files"
  ON storage.objects
  FOR DELETE
  TO authenticated
  USING (
    bucket_id = 'content-files' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );
