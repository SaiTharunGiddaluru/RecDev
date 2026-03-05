-- migrations/002_auth_trigger.sql
-- Auto-create a public.users row when a new user signs up in Supabase Auth

-- Function to handle the trigger logic
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.users (
    id, 
    username, 
    display_name, 
    avatar_url,
    created_at,
    updated_at
  )
  values (
    new.id,
    -- Extract username from email, or use ID if email isn't available
    coalesce(split_part(new.email, '@', 1), new.id::text),
    -- Default display name to full_name if present in raw_user_meta_data
    new.raw_user_meta_data->>'full_name',
    -- Default avatar if present
    new.raw_user_meta_data->>'avatar_url',
    now(),
    now()
  );
  return new;
end;
$$ language plpgsql security definer;

-- Trigger attached to auth.users
create or replace trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
