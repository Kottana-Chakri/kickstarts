-- Complete Supabase Setup SQL
-- Copy and paste this entire file into your Supabase SQL editor
-- Go to: https://bwaauxredladtpqabczp.supabase.co/project/default/sql

-- ===============================================
-- STEP 1: Create tasks table
-- ===============================================

CREATE TABLE IF NOT EXISTS tasks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  title text NOT NULL,
  description text,
  intent_audio_url text,
  intent_transcription text,
  content_url text,
  content_type text CHECK (content_type IN ('pdf', 'link')),
  total_topics integer DEFAULT 0,
  completed_topics integer DEFAULT 0,
  next_study_date timestamptz DEFAULT now(),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;

-- Policy for users to read their own tasks
CREATE POLICY "Users can read own tasks"
  ON tasks
  FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

-- Policy for users to insert their own tasks
CREATE POLICY "Users can insert own tasks"
  ON tasks
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

-- Policy for users to update their own tasks
CREATE POLICY "Users can update own tasks"
  ON tasks
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Policy for users to delete their own tasks
CREATE POLICY "Users can delete own tasks"
  ON tasks
  FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- Create updated_at trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_tasks_updated_at
  BEFORE UPDATE ON tasks
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ===============================================
-- STEP 2: Create storage buckets and policies
-- ===============================================

-- Create audio recordings bucket
INSERT INTO storage.buckets (id, name, public)
VALUES ('audio-recordings', 'audio-recordings', true)
ON CONFLICT (id) DO NOTHING;

-- Create content files bucket
INSERT INTO storage.buckets (id, name, public)
VALUES ('content-files', 'content-files', true)
ON CONFLICT (id) DO NOTHING;

-- Policy for audio recordings - users can upload their own files
CREATE POLICY "Users can upload own audio recordings"
  ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'audio-recordings' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Policy for audio recordings - users can read their own files
CREATE POLICY "Users can read own audio recordings"
  ON storage.objects
  FOR SELECT
  TO authenticated
  USING (
    bucket_id = 'audio-recordings' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Policy for audio recordings - users can delete their own files
CREATE POLICY "Users can delete own audio recordings"
  ON storage.objects
  FOR DELETE
  TO authenticated
  USING (
    bucket_id = 'audio-recordings' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Policy for content files - users can upload their own files
CREATE POLICY "Users can upload own content files"
  ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'content-files' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Policy for content files - users can read their own files
CREATE POLICY "Users can read own content files"
  ON storage.objects
  FOR SELECT
  TO authenticated
  USING (
    bucket_id = 'content-files' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Policy for content files - users can delete their own files
CREATE POLICY "Users can delete own content files"
  ON storage.objects
  FOR DELETE
  TO authenticated
  USING (
    bucket_id = 'content-files' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- ===============================================
-- Setup complete! 
-- Your KickStartX app should now work properly.
-- ===============================================
