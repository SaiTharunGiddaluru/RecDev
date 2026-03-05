-- migrations/001_schema.sql
-- Core Schema for RekSystem

-- 1. unified media table (books, movies, music)
create table
  public.media (
    id uuid primary key default gen_random_uuid (),
    title text not null,
    creator text, -- author/director/artist
    type text check (type in ('book', 'movie', 'music')),
    release_year int,
    genre text,
    themes text[],
    description text,
    cover_url text,
    created_at timestamp default now()
  );

create index media_type_idx on public.media (type);
create index media_genre_idx on public.media (genre);
create index media_themes_gin_idx on public.media using gin (themes);

-- 2. users table (extends auth.users)
create table
  public.users (
    id uuid primary key references auth.users (id) on delete cascade,
    username text unique not null,
    display_name text,
    avatar_url text,
    bio text,
    taste_identity text,
    created_at timestamp default now(),
    updated_at timestamp default now()
  );

-- 3. user_library (what users added)
create table
  public.user_library (
    id uuid primary key default gen_random_uuid (),
    user_id uuid not null references public.users (id) on delete cascade,
    media_id uuid not null references public.media (id) on delete cascade,
    added_at timestamp default now(),
    status text check (status in ('planned', 'completed', 'dropped')),
    unique (user_id, media_id)
  );

create index user_library_user_id_idx on public.user_library (user_id);

-- 4. threads (Salon discussions)
create table
  public.threads (
    id uuid primary key default gen_random_uuid (),
    media_id uuid not null references public.media (id) on delete cascade,
    title text not null,
    created_by uuid not null references public.users (id) on delete restrict,
    active_count int default 0,
    created_at timestamp default now(),
    updated_at timestamp default now()
  );

create index threads_media_id_idx on public.threads (media_id);
create index threads_created_by_idx on public.threads (created_by);

-- 5. messages (inside threads)
create table
  public.messages (
    id uuid primary key default gen_random_uuid (),
    thread_id uuid not null references public.threads (id) on delete cascade,
    user_id uuid not null references public.users (id) on delete restrict,
    content text not null,
    created_at timestamp default now()
  );

create index messages_thread_id_idx on public.messages (thread_id);
create index messages_user_id_idx on public.messages (user_id);

-- 6. drift_metrics
create table
  public.drift_metrics (
    id uuid primary key default gen_random_uuid (),
    user_id uuid not null references public.users (id) on delete cascade,
    stability_score numeric default 0,
    drift_direction text,
    week_delta numeric default 0,
    calculated_at timestamp default now(),
    unique (user_id, calculated_at)
  );

create index drift_metrics_user_id_idx on public.drift_metrics (user_id);

-- 7. notifications
create table
  public.notifications (
    id uuid primary key default gen_random_uuid (),
    user_id uuid not null references public.users (id) on delete cascade,
    type text not null, -- 'reply', 'recommendation', 'alert'
    reference_id uuid,  -- e.g., an associated thread or message id
    is_read boolean default false,
    created_at timestamp default now()
  );

create index notifications_user_id_idx on public.notifications (user_id);
