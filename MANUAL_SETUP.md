# Manual Supabase Setup Guide

If you can't access the SQL editor, follow these manual steps:

## Step 1: Create Tasks Table

1. Go to https://bwaauxredladtpqabczp.supabase.co
2. Click **"Table Editor"** in the left sidebar
3. Click **"Create a new table"**
4. Set table name: `tasks`
5. Add these columns:

| Column Name | Type | Default Value | Constraints |
|-------------|------|---------------|-------------|
| id | uuid | gen_random_uuid() | Primary Key |
| user_id | uuid | - | Foreign Key to auth.users(id) |
| title | text | - | Not Null |
| description | text | - | - |
| intent_audio_url | text | - | - |
| intent_transcription | text | - | - |
| content_url | text | - | - |
| content_type | text | - | Check: IN ('pdf', 'link') |
| total_topics | integer | 0 | - |
| completed_topics | integer | 0 | - |
| next_study_date | timestamptz | now() | - |
| created_at | timestamptz | now() | - |
| updated_at | timestamptz | now() | - |

6. Enable RLS (Row Level Security)
7. Create policies:
   - Allow users to read their own tasks
   - Allow users to insert their own tasks
   - Allow users to update their own tasks
   - Allow users to delete their own tasks

## Step 2: Create Storage Buckets

1. Click **"Storage"** in the left sidebar
2. Click **"Create bucket"**
3. Create bucket named: `audio-recordings`
   - Set as **Public**
   - ⚠️ **IMPORTANT**: After creating, click on the bucket
   - Go to **"Policies"** tab
   - Click **"New Policy"** and add these policies:
     - **INSERT policy**: Allow authenticated users to upload files in their own folder (path starts with their user ID)
     - **SELECT policy**: Allow authenticated users to read files in their own folder
     - **DELETE policy**: Allow authenticated users to delete files in their own folder

4. Create another bucket named: `content-files`
   - Set as **Public**
   - Add the same policies as above

### Quick Policy Template
For each bucket, use this SQL template in the policy editor:

**INSERT Policy:**
```sql
bucket_id = 'BUCKET_NAME' AND auth.uid()::text = (storage.foldername(name))[1]
```

**SELECT Policy:**
```sql
bucket_id = 'BUCKET_NAME' AND auth.uid()::text = (storage.foldername(name))[1]
```

**DELETE Policy:**
```sql
bucket_id = 'BUCKET_NAME' AND auth.uid()::text = (storage.foldername(name))[1]
```

Replace `BUCKET_NAME` with either `audio-recordings` or `content-files`.

## Step 3: Test the Setup

1. Go back to your KickStartX app: http://localhost:5173
2. Sign up for a new account
3. Try creating a task
4. Check browser console (F12) for any errors

## Troubleshooting

If you still get errors:
- Check that both buckets exist and are public
- Verify RLS policies are set correctly
- Ensure your user has proper permissions
- Check the browser console for specific error messages
