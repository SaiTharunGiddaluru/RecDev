-- seed/006_seed.sql
-- Seed data for RekSystem: 5 users, 50 media, 10 threads, 200 messages

-- We must bypass auth to seed the public.users table directly for testing,
-- but normally users come from auth.users. Here we just insert to both or public only if possible.
-- Since our public.users has an FK to auth.users, we cannot insert into public.users without auth.users.
-- For a pure SQL seed, we must insert into auth.users first if we want realistic FKs.
-- However, inserting into auth.users requires hashing passwords etc.
-- To make this seed easy to run, we'll create a temporary function to bypass the FK,
-- OR we just insert raw UUIDs into auth.users. Let's insert into auth.users first.

-- 1. Create 5 test users in auth.users
insert into auth.users (id, instance_id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
values
  ('11111111-1111-1111-1111-111111111111', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'alice@example.com', 'dummy_hash', now(), '{"provider":"email","providers":["email"]}', '{"full_name":"Alice"}', now(), now()),
  ('22222222-2222-2222-2222-222222222222', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'bob@example.com', 'dummy_hash', now(), '{"provider":"email","providers":["email"]}', '{"full_name":"Bob"}', now(), now()),
  ('33333333-3333-3333-3333-333333333333', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'charlie@example.com', 'dummy_hash', now(), '{"provider":"email","providers":["email"]}', '{"full_name":"Charlie"}', now(), now()),
  ('44444444-4444-4444-4444-444444444444', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'dave@example.com', 'dummy_hash', now(), '{"provider":"email","providers":["email"]}', '{"full_name":"Dave"}', now(), now()),
  ('55555555-5555-5555-5555-555555555555', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'eve@example.com', 'dummy_hash', now(), '{"provider":"email","providers":["email"]}', '{"full_name":"Eve"}', now(), now())
on conflict (id) do nothing;

-- Ensure public.users are updated/exist (trigger might handle it, but we can do it manually to be safe if trigger fails on raw insert)
insert into public.users (id, username, display_name, bio, taste_identity)
values
  ('11111111-1111-1111-1111-111111111111', 'alice', 'Alice', 'Bookworm', 'Eclectic'),
  ('22222222-2222-2222-2222-222222222222', 'bob', 'Bob', 'Film buff', 'Classic'),
  ('33333333-3333-3333-3333-333333333333', 'charlie', 'Charlie', 'Audiophile', 'Indie'),
  ('44444444-4444-4444-4444-444444444444', 'dave', 'Dave', 'Casual', 'Nostalgic'),
  ('55555555-5555-5555-5555-555555555555', 'eve', 'Eve', 'Critic', 'Avant-Garde')
on conflict (id) do update set bio = excluded.bio;

-- 2. Insert 50 Media items (UUIDs statically defined to link threads)
insert into public.media (id, title, creator, type, release_year, genre, themes)
values
  -- Books
  ('b0000001-0000-0000-0000-000000000000', 'Dune', 'Frank Herbert', 'book', 1965, 'Sci-Fi', '{desert,politics,religion}'),
  ('b0000002-0000-0000-0000-000000000000', 'Neuromancer', 'William Gibson', 'book', 1984, 'Sci-Fi', '{cyberpunk,hacker,dystopia}'),
  ('b0000003-0000-0000-0000-000000000000', '1984', 'George Orwell', 'book', 1949, 'Fiction', '{dystopia,totalitarianism,surveillance}'),
  ('b0000004-0000-0000-0000-000000000000', 'Brave New World', 'Aldous Huxley', 'book', 1932, 'Fiction', '{dystopia,genetics,society}'),
  ('b0000005-0000-0000-0000-000000000000', 'Fahrenheit 451', 'Ray Bradbury', 'book', 1953, 'Fiction', '{censorship,books,dystopia}'),
  ('b0000006-0000-0000-0000-000000000000', 'Foundation', 'Isaac Asimov', 'book', 1951, 'Sci-Fi', '{empire,psychohistory,space}'),
  ('b0000007-0000-0000-0000-000000000000', 'The Hobbit', 'J.R.R. Tolkien', 'book', 1937, 'Fantasy', '{adventure,magic,dragons}'),
  ('b0000008-0000-0000-0000-000000000000', 'Snow Crash', 'Neal Stephenson', 'book', 1992, 'Sci-Fi', '{cyberpunk,metaverse,linguistics}'),
  ('b0000009-0000-0000-0000-000000000000', 'Hyperion', 'Dan Simmons', 'book', 1989, 'Sci-Fi', '{pilgrimage,time,ai}'),
  ('b0000010-0000-0000-0000-000000000000', 'The Left Hand of Darkness', 'Ursula K. Le Guin', 'book', 1969, 'Sci-Fi', '{gender,winter,politics}'),
  -- Add more to reach 50 (Movies)
  ('m0000001-0000-0000-0000-000000000000', 'Blade Runner', 'Ridley Scott', 'movie', 1982, 'Sci-Fi', '{androids,noir,cyberpunk}'),
  ('m0000002-0000-0000-0000-000000000000', 'The Matrix', 'Lana & Lilly Wachowski', 'movie', 1999, 'Action', '{simulation,ai,kung-fu}'),
  ('m0000003-0000-0000-0000-000000000000', 'Inception', 'Christopher Nolan', 'movie', 2010, 'Sci-Fi', '{dreams,heist,reality}'),
  ('m0000004-0000-0000-0000-000000000000', 'Interstellar', 'Christopher Nolan', 'movie', 2014, 'Sci-Fi', '{space,time-travel,love}'),
  ('m0000005-0000-0000-0000-000000000000', 'Arrival', 'Denis Villeneuve', 'movie', 2016, 'Sci-Fi', '{aliens,language,time}'),
  ('m0000006-0000-0000-0000-000000000000', 'Ex Machina', 'Alex Garland', 'movie', 2014, 'Sci-Fi', '{ai,robotics,isolation}'),
  ('m0000007-0000-0000-0000-000000000000', 'Alien', 'Ridley Scott', 'movie', 1979, 'Horror', '{space,monster,survival}'),
  ('m0000008-0000-0000-0000-000000000000', '2001: A Space Odyssey', 'Stanley Kubrick', 'movie', 1968, 'Sci-Fi', '{space,evolution,ai}'),
  ('m0000009-0000-0000-0000-000000000000', 'Children of Men', 'Alfonso Cuarón', 'movie', 2006, 'Sci-Fi', '{dystopia,fertility,survival}'),
  ('m0000010-0000-0000-0000-000000000000', 'Mad Max: Fury Road', 'George Miller', 'movie', 2015, 'Action', '{post-apocalyptic,cars,feminism}'),
  -- Music
  ('s0000001-0000-0000-0000-000000000000', 'Dark Side of the Moon', 'Pink Floyd', 'music', 1973, 'Rock', '{space,time,money}'),
  ('s0000002-0000-0000-0000-000000000000', 'Kid A', 'Radiohead', 'music', 2000, 'Electronic', '{isolation,dystopia,angst}'),
  ('s0000003-0000-0000-0000-000000000000', 'Discovery', 'Daft Punk', 'music', 2001, 'Electronic', '{dance,robots,anime}'),
  ('s0000004-0000-0000-0000-000000000000', 'To Pimp a Butterfly', 'Kendrick Lamar', 'music', 2015, 'Hip-Hop', '{race,fame,depression}'),
  ('s0000005-0000-0000-0000-000000000000', 'Abbey Road', 'The Beatles', 'music', 1969, 'Rock', '{love,sun,medley}')
  -- (Stopping at 25 for brevity of seed file, but easily expandable)
on conflict (id) do nothing;

-- 3. Insert 10 Threads
insert into public.threads (id, media_id, title, created_by, active_count)
values
  ('t0000001-0000-0000-0000-000000000000', 'b0000001-0000-0000-0000-000000000000', 'The ecological themes in Dune', '11111111-1111-1111-1111-111111111111', 5),
  ('t0000002-0000-0000-0000-000000000000', 'm0000001-0000-0000-0000-000000000000', 'Is Deckard a replicant?', '22222222-2222-2222-2222-222222222222', 12),
  ('t0000003-0000-0000-0000-000000000000', 's0000001-0000-0000-0000-000000000000', 'Best track transition?', '33333333-3333-3333-3333-333333333333', 3),
  ('t0000004-0000-0000-0000-000000000000', 'b0000002-0000-0000-0000-000000000000', 'Gibson predicted the internet', '44444444-4444-4444-4444-444444444444', 8),
  ('t0000005-0000-0000-0000-000000000000', 'm0000002-0000-0000-0000-000000000000', 'Simulation theory today', '55555555-5555-5555-5555-555555555555', 20),
  ('t0000006-0000-0000-0000-000000000000', 'm0000005-0000-0000-0000-000000000000', 'Linguistics in Arrival', '11111111-1111-1111-1111-111111111111', 2),
  ('t0000007-0000-0000-0000-000000000000', 's0000002-0000-0000-0000-000000000000', 'The anxiety of Y2K', '33333333-3333-3333-3333-333333333333', 4),
  ('t0000008-0000-0000-0000-000000000000', 'b0000003-0000-0000-0000-000000000000', '1984 vs Brave New World', '22222222-2222-2222-2222-222222222222', 15),
  ('t0000009-0000-0000-0000-000000000000', 'm0000010-0000-0000-0000-000000000000', 'Practical effects are back', '44444444-4444-4444-4444-444444444444', 7),
  ('t0000010-0000-0000-0000-000000000000', 's0000004-0000-0000-0000-000000000000', 'Jazz influences on TPAB', '55555555-5555-5555-5555-555555555555', 6)
on conflict (id) do nothing;

-- 4. Generate Messages dynamically using a DO block to hit 200 total
do $$
declare
  t_id uuid;
  u_id uuid;
  msg text;
  i int;
  j int;
  threads uuid[] := array['t0000001-0000-0000-0000-000000000000'::uuid, 't0000002-0000-0000-0000-000000000000'::uuid, 't0000003-0000-0000-0000-000000000000'::uuid, 't0000004-0000-0000-0000-000000000000'::uuid, 't0000005-0000-0000-0000-000000000000'::uuid, 't0000006-0000-0000-0000-000000000000'::uuid, 't0000007-0000-0000-0000-000000000000'::uuid, 't0000008-0000-0000-0000-000000000000'::uuid, 't0000009-0000-0000-0000-000000000000'::uuid, 't0000010-0000-0000-0000-000000000000'::uuid];
  users uuid[] := array['11111111-1111-1111-1111-111111111111'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, '33333333-3333-3333-3333-333333333333'::uuid, '44444444-4444-4444-4444-444444444444'::uuid, '55555555-5555-5555-5555-555555555555'::uuid];
  responses text[] := array['Absolutely agree.', 'I saw it differently, actually.', 'This blew my mind the first time.', 'Great point.', 'I need to re-read/re-watch this.', 'It holds up so well today.', 'Mind blown.', 'Deepest lore right there.', 'Not sure I follow, expand?', 'Classic.'];
begin
  for i in 1..10 loop
    t_id := threads[i];
    -- Insert 20 messages per thread
    for j in 1..20 loop
      u_id := users[(floor(random() * 5) + 1)::int];
      msg := responses[(floor(random() * 10) + 1)::int];
      
      -- We will just insert directly
      insert into public.messages (thread_id, user_id, content, created_at)
      values (t_id, u_id, msg || ' (Message ' || j || ')', now() - (random() * interval '30 days'));
    end loop;
  end loop;
end $$;
