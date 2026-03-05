# RekSystem API Contracts (PostgREST)

Because we are using Supabase directly, we use **PostgREST** for our backend. All endpoints are automatically generated from our Postgres schema.

Base URL: `https://<PROJECT_REF>.supabase.co/rest/v1`
Headers required:
```
apikey: {SUPABASE_ANON_KEY}
Authorization: Bearer {JWT_TOKEN}  # For authenticated routes
```

---

## 1. Users (Profiles)
Get and update user profiles.

### Get user profile
```http
GET /users?id=eq.<uuid>
```

### Update user profile
```http
PATCH /users?id=eq.<uuid>
Content-Type: application/json

{
  "display_name": "New Name",
  "bio": "Updated bio..."
}
```

---

## 2. Media
Get unify catalog items (Books, Movies, Music).

### Get media by type
```http
GET /media?type=eq.book
```

### Search media by title
```http
GET /media?title=ilike.*matrix*
```

---

## 2. User Library
Get personal collections. Requires authentication (RLS enforced).

### Get user library (with media details via foreign key join)
```http
GET /user_library?select=*,media(*)&user_id=eq.<uuid>
```

### Add to library
```http
POST /user_library
Content-Type: application/json

{
  "user_id": "<uuid>",
  "media_id": "<uuid>",
  "status": "planned"
}
```

---

## 3. Threads (Salon)
Discussions linked to media items.

### Get threads for a specific media item
```http
GET /threads?media_id=eq.<uuid>
```

### Create new thread
```http
POST /threads
Content-Type: application/json

{
  "media_id": "<uuid>",
  "title": "Discussion title...",
  "created_by": "<uuid>"
}
```

---

## 4. Messages (Realtime enabled)
Messages inside a thread.

### Get messages ordered by creation time (descending or ascending)
```http
GET /messages?thread_id=eq.<uuid>&order=created_at.asc
```

### Post a message
```http
POST /messages
Content-Type: application/json

{
  "thread_id": "<uuid>",
  "user_id": "<uuid>",
  "content": "My thoughts on this..."
}
```

---

## 5. Drift Metrics
Taste stability and direction.

### Get user's drift
```http
GET /drift_metrics?user_id=eq.<uuid>&order=calculated_at.desc&limit=1
```

---

## 7. Notifications
In-app notifications for users.

### Get unread notifications
```http
GET /notifications?user_id=eq.<uuid>&is_read=eq.false&order=created_at.desc
```

### Mark notification as read
```http
PATCH /notifications?id=eq.<uuid>
Content-Type: application/json

{
  "is_read": true
}
```

---

## 8. Edge Functions
Base URL: `https://<PROJECT_REF>.supabase.co/functions/v1`

### Get Recommendations
```http
POST /recommendation_engine
Authorization: Bearer {USER_JWT}
```

### Recalculate Drift (Manual trigger)
```http
POST /calculate_drift
Authorization: Bearer {USER_JWT}
```
