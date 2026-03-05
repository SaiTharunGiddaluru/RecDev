# RekSystem — Supabase Backend

This is an entirely Supabase-driven backend for the RekSystem app. It provides a robust, real-time Postgres database, Row Level Security (RLS) policies, Edge Functions, and Storage all managed through Supabase platform natively. 

## Project Structure

```
RekSystem_Backend/
├── migrations/
│   ├── 001_schema.sql         # 7 core tables + indexes
│   ├── 002_auth_trigger.sql   # Auth sync trigger
│   ├── 003_rls_policies.sql   # RLS policy matrix
│   ├── 004_storage.sql        # Storage buckets
│   └── 005_realtime.sql       # Realtime pub-sub
├── edge-functions/            # Deno/TypeScript serverless functions
│   ├── calculate_drift/
│   ├── increment_active_count/
│   └── recommendation_engine/
├── seed/
│   └── 006_seed.sql           # Test data
└── docs/
    ├── API_DOCS.md            # PostgREST query patterns
    └── POSTMAN_COLLECTION.json
```

## Setup & Deployment Guide

### 1. Create Supabase Project
1. Go to [supabase.com](https://supabase.com) and create a new project.
2. Go to **Project Settings -> API** to find your `Project URL` and `anon key`, as well as your `service_role key`.

### 2. Run Database Migrations
Go to the **SQL Editor** in your Supabase dashboard and run these files *in order*:

1. `migrations/001_schema.sql`
2. `migrations/002_auth_trigger.sql`
3. `migrations/003_rls_policies.sql`
4. `migrations/004_storage.sql`
5. `migrations/005_realtime.sql`
6. `seed/006_seed.sql` (Optional: Populates 5 users, 25 media items, 10 threads, 200 messages)

### 3. Deploy Edge Functions

You need the [Supabase CLI](https://supabase.com/docs/guides/cli) installed locally.

```bash
# Link your project
supabase link --project-ref your-project-id

# Set secrets for the edge functions
supabase secrets set SUPABASE_URL=https://your-project.supabase.co
supabase secrets set SUPABASE_ANON_KEY=your-anon-key
supabase secrets set SUPABASE_SERVICE_ROLE_KEY=your-service-role-key

# Deploy all functions
supabase functions deploy calculate_drift
supabase functions deploy increment_active_count
supabase functions deploy recommendation_engine
```

### 4. Connect Frontend

Your frontend natively communicates directly with the Supabase PostgREST API and Edge Functions. Simply provide your Supabase URL and Anon Key to whatever Supabase client you are using (e.g. `supabase-swift` for iOS natively).
