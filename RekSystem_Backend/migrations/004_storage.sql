-- migrations/004_storage.sql
-- Storage buckets and policies

-- 1. media-covers (Public read)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('media-covers', 'media-covers', true, 5242880, '{image/jpeg,image/png,image/webp}'); -- 5MB

-- Storage Policies for media-covers
create policy "media-covers: public select" on storage.objects for select using (bucket_id = 'media-covers');
create policy "media-covers: auth insert" on storage.objects for insert with check (
  bucket_id = 'media-covers' and auth.role() = 'authenticated'
);

-- 2. user-avatars (Authenticated read)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('user-avatars', 'user-avatars', false, 2097152, '{image/jpeg,image/png,image/webp}'); -- 2MB

-- Storage Policies for user-avatars
create policy "user-avatars: auth select" on storage.objects for select using (
  bucket_id = 'user-avatars' and auth.role() = 'authenticated'
);
create policy "user-avatars: owner insert" on storage.objects for insert with check (
  bucket_id = 'user-avatars' and auth.uid()::text = (storage.foldername(name))[1]
);
create policy "user-avatars: owner update" on storage.objects for update using (
  bucket_id = 'user-avatars' and auth.uid()::text = (storage.foldername(name))[1]
);
create policy "user-avatars: owner delete" on storage.objects for delete using (
  bucket_id = 'user-avatars' and auth.uid()::text = (storage.foldername(name))[1]
);

-- 3. thread-attachments (Private, only thread participants/owners depending on future needs)
insert into storage.buckets (id, name, public, file_size_limit)
values ('thread-attachments', 'thread-attachments', false, 10485760); -- 10MB

-- Fast implementation: only authenticated can read/write for now
create policy "thread-attachments: auth select" on storage.objects for select using (
  bucket_id = 'thread-attachments' and auth.role() = 'authenticated'
);
create policy "thread-attachments: auth insert" on storage.objects for insert with check (
  bucket_id = 'thread-attachments' and auth.role() = 'authenticated'
);
create policy "thread-attachments: owner delete" on storage.objects for delete using (
  bucket_id = 'thread-attachments' and auth.uid() = owner
);
