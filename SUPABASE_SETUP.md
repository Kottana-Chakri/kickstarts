# Supabase Setup Guide

Follow these steps to make the app fully functional.

## 1. Environment Variables ✅ COMPLETED
The `.env` file has been created with your Supabase credentials:

```
VITE_SUPABASE_URL=https://bwaauxredladtpqabczp.supabase.co
VITE_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJ3YWF1eHJlZGxhZHRwcWFiY3pwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQ4MjYzNTYsImV4cCI6MjA3MDQwMjM1Nn0.dcf1zXA2aySYuZo9ZBH7uGMwj5ZpQtsI-VH33_Hos-E
```
✅ Dev server has been restarted and is now running on http://localhost:5173/

## 2. Database & Storage Migration ⚠️ **REQUIRED - DO THIS NOW**
**You MUST run these SQL commands in your Supabase dashboard for the app to work:**

### **Method 1: Via Supabase Dashboard (Recommended)**
1. Go to your Supabase project: https://bwaauxredladtpqabczp.supabase.co
2. Click on **"SQL Editor"** in the left sidebar (or try the direct link: https://supabase.com/dashboard/project/bwaauxredladtpqabczp/sql)
3. Click **"New Query"** 
4. Copy the ENTIRE content from `complete-supabase-setup.sql` (located in the root directory)
5. Paste it into the SQL editor
6. Click **"Run"** to create all tables, buckets, and policies

### **Method 2: Via Table Editor (Alternative)**
If SQL Editor doesn't work:
1. Go to https://bwaauxredladtpqabczp.supabase.co
2. Click **"Table Editor"** in the left sidebar
3. Click **"Create a new table"**
4. Manually create the `tasks` table with the required columns
5. Then go to **"Storage"** > **"Create bucket"** to add storage buckets

### **Method 3: Via Supabase CLI (Advanced)**
```bash
npx supabase db push
```

**⚠️ The app will NOT work until you complete this step!**

This creates:
- `tasks` table (tracks study tasks and progress)
- Storage buckets: `audio-recordings`, `content-files`
- RLS policies for per-user access

**Alternative method:**
- Copy content from `supabase/migrations/20250719084313_violet_flower.sql` and run it
- Then copy content from `supabase/migrations/20250719084321_twilight_shrine.sql` and run it

## 3. Buckets (If Not Using Migration)
In Supabase Dashboard > Storage create public buckets:
- `audio-recordings`
- `content-files`

## 4. Required Table: tasks
Columns:
- id (uuid, pk, default gen_random_uuid())
- user_id (uuid, references auth.users)
- title text
- description text
- intent_audio_url text
- intent_transcription text
- content_url text
- content_type text ('pdf' | 'link')
- total_topics int
- completed_topics int
- next_study_date timestamptz
- created_at timestamptz
- updated_at timestamptz

## 5. Updating Progress
Study session now updates `completed_topics` and advances `next_study_date` by 1 day when Mark as Complete is pressed.

## 6. Common Issues
| Issue | Fix |
|-------|-----|
| Auth modal shows warning | Add env vars & restart dev server |
| Upload fails | Confirm buckets exist & are public | 
| 401 on tasks | Ensure you are logged in & policies applied |

## 7. Optional Improvements
- Add optimistic UI for progress updates in dashboard.
- Add real AI-generated challenges.
- Add audio transcription service.

## 8. Security Notes
Never expose service_role key in frontend. Use only anon key here. For server-side enrichment (e.g. AI), deploy a backend.

---
Happy building! 🚀
