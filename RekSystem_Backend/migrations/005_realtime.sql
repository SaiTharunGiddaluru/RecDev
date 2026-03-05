-- migrations/005_realtime.sql
-- Enable Realtime for specific tables (messages and threads)

-- First, ensure the publication for realtime exists (it usually does in Supabase)
-- We use "supabase_realtime" which is the default name
-- Need to alter the publication to include our tables

begin;
  -- Remove tables if they are already in the publication (safe guard)
  -- The following commands assume 'supabase_realtime' publication exists
  -- If you configure via SQL Editor, this adds them to the replication stream
  
  -- Attempt to create publication if not exists (usually managed by Supabase, but good measure)
  -- create publication supabase_realtime if not exists;

  -- Add to publication
  alter publication supabase_realtime add table public.messages;
  alter publication supabase_realtime add table public.threads;
commit;
