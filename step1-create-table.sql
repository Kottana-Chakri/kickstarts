-- STEP 1: Create the tasks table first
-- Copy and run this section alone:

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
