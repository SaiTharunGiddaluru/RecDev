-- migrations/003_rls_policies.sql
-- Row Level Security (RLS) policies for all tables

-- 1. users
alter table public.users enable row level security;
create policy "users: public select" on public.users for select using (true);
create policy "users: owner update" on public.users for update using (auth.uid() = id);

-- 2. media
alter table public.media enable row level security;
-- Unified media catalog is world-readable
create policy "media: public select" on public.media for select using (true);
-- To allow the Edge Function to insert missing media, we allow authenticated users to insert,
-- or we can restrict it to service role. Let's allow authenticated users to add missing catalog items.
create policy "media: auth insert" on public.media for insert with check (auth.role() = 'authenticated');
-- Updates/Deletes restricted (could add an admin role later)
create policy "media: service role update" on public.media for update using (false); 
create policy "media: service role delete" on public.media for delete using (false);

-- 3. user_library
alter table public.user_library enable row level security;
create policy "user_library: owner select" on public.user_library for select using (auth.uid() = user_id);
create policy "user_library: owner insert" on public.user_library for insert with check (auth.uid() = user_id);
create policy "user_library: owner update" on public.user_library for update using (auth.uid() = user_id);
create policy "user_library: owner delete" on public.user_library for delete using (auth.uid() = user_id);

-- 4. threads
alter table public.threads enable row level security;
create policy "threads: public select" on public.threads for select using (true);
create policy "threads: auth insert" on public.threads for insert with check (
  auth.role() = 'authenticated' and auth.uid() = created_by
);
create policy "threads: creator update" on public.threads for update using (auth.uid() = created_by);
create policy "threads: creator delete" on public.threads for delete using (auth.uid() = created_by);

-- 5. messages
alter table public.messages enable row level security;
create policy "messages: public select" on public.messages for select using (true);
create policy "messages: auth insert" on public.messages for insert with check (
  auth.role() = 'authenticated' and auth.uid() = user_id
);
-- Note: As per requirements, update is not explicitly allowed, only delete by owner
create policy "messages: owner delete" on public.messages for delete using (auth.uid() = user_id);

-- 6. drift_metrics
alter table public.drift_metrics enable row level security;
create policy "drift_metrics: owner select" on public.drift_metrics for select using (auth.uid() = user_id);
-- Insert/Update restricted to service role only (which bypasses RLS). 
-- Users cannot write their own drift metrics.
create policy "drift_metrics: no user write" on public.drift_metrics for insert with check (false);
create policy "drift_metrics: no user update" on public.drift_metrics for update using (false);
create policy "drift_metrics: no user delete" on public.drift_metrics for delete using (false);

-- 7. notifications
alter table public.notifications enable row level security;
create policy "notifications: owner select" on public.notifications for select using (auth.uid() = user_id);
create policy "notifications: owner update" on public.notifications for update using (auth.uid() = user_id);
-- Insert via service role (or edge functions/triggers)
create policy "notifications: no user insert" on public.notifications for insert with check (false);
create policy "notifications: no user delete" on public.notifications for delete using (false);
