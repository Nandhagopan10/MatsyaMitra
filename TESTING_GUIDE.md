# MatsyaMitra Database Testing Guide

This guide will help you test and verify that your PostgreSQL schema is working correctly in Supabase.

## 🚀 Quick Start Testing

### Step 1: Apply the Schema Migration

**Option A: Using Supabase Dashboard**
1. Go to your [Supabase Dashboard](https://app.supabase.com)
2. Select your project
3. Navigate to **SQL Editor** (left sidebar)
4. Click **New Query**
5. Copy and paste the contents of `supabase/migrations/001_initial_schema.sql`
6. Click **Run** (or press `Ctrl+Enter`)
7. Verify you see "Success. No rows returned" message

**Option B: Using Supabase CLI**
```bash
# Make sure you're in the project directory
cd "e:\Fishing ai - Copy\matsyamitra"

# Initialize Supabase (if not already done)
supabase init

# Link to your remote project
supabase link --project-ref your-project-ref

# Push migrations
supabase db push
```

---

## ✅ Step 2: Insert Test Data

In the **SQL Editor**, run the test data script:

```sql
-- Copy and paste contents from: supabase/migrations/002_test_data.sql
```

This will insert:
- 4 sample fishing zones (Chennai, Pondicherry, Kanyakumari)
- 7 sample predictions with various availability levels

---

## 🧪 Step 3: Run Verification Tests

### Test 1: Verify Tables Exist ✓

```sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
    AND table_name IN ('users', 'zones', 'predictions', 'catch_logs', 'feedback')
ORDER BY table_name;
```

**Expected Result:** 5 rows showing all table names

---

### Test 2: Verify RLS is Enabled ✓

```sql
SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
    AND tablename IN ('users', 'zones', 'predictions', 'catch_logs', 'feedback');
```

**Expected Result:** All tables should have `rowsecurity = t` (true)

---

### Test 3: View All Zones ✓

```sql
SELECT id, latitude, longitude, grid_label
FROM zones
ORDER BY grid_label;
```

**Expected Result:** 4 zones displayed

---

### Test 4: View All Predictions ✓

```sql
SELECT 
    z.grid_label,
    p.date,
    p.availability_level,
    p.probability_score,
    p.sst,
    p.wind_speed
FROM predictions p
JOIN zones z ON p.zone_id = z.id
ORDER BY p.date DESC, z.grid_label;
```

**Expected Result:** 7 predictions with zone information

---

### Test 5: Query High Availability Zones ✓

```sql
SELECT 
    z.grid_label,
    p.date,
    p.availability_level,
    p.probability_score
FROM predictions p
JOIN zones z ON p.zone_id = z.id
WHERE p.availability_level = 'High'
    AND p.date >= CURRENT_DATE
ORDER BY p.probability_score DESC;
```

**Expected Result:** Only predictions with "High" availability

---

### Test 6: Verify Indexes ✓

```sql
SELECT tablename, indexname
FROM pg_indexes
WHERE schemaname = 'public'
    AND tablename IN ('predictions', 'catch_logs', 'feedback')
ORDER BY tablename, indexname;
```

**Expected Result:** Multiple indexes including:
- `idx_predictions_zone_id`
- `idx_predictions_date`
- `idx_catch_logs_user_id`
- `idx_feedback_zone_id`

---

### Test 7: View RLS Policies ✓

```sql
SELECT tablename, policyname, cmd
FROM pg_policies
WHERE schemaname = 'public'
ORDER BY tablename, policyname;
```

**Expected Result:** Multiple policies including:
- "Predictions are publicly readable" (SELECT)
- "Users can insert own catch logs" (INSERT)
- "Users can insert feedback" (INSERT)

---

## 🔐 Step 4: Test Row Level Security

### Test RLS for Predictions (Should Work - Public Read)

```sql
-- This should work for authenticated users
SELECT COUNT(*) FROM predictions;
```

**Expected Result:** Returns count of predictions (7)

---

### Test RLS for Catch Logs (Requires Authentication)

To properly test catch logs and feedback, you need to:

1. **Create a test user** via Supabase Auth:
   - Go to **Authentication** → **Users** in Supabase Dashboard
   - Click **Add User** → **Create new user**
   - Enter email and password
   - Copy the user's UUID

2. **Insert test catch log** (replace `USER_UUID` with actual UUID):

```sql
-- First, manually insert a user record (normally done by trigger)
INSERT INTO users (id, name, language, boat_type)
VALUES ('USER_UUID_HERE', 'Test Fisher', 'en', 'Traditional Boat');

-- Insert a catch log
INSERT INTO catch_logs (
    user_id, zone_id, species, weight, bait, depth, 
    latitude, longitude, timestamp
)
VALUES (
    'USER_UUID_HERE',
    (SELECT id FROM zones WHERE grid_label = 'Chennai Coast A1' LIMIT 1),
    'Mackerel',
    2.5,
    'Shrimp',
    15.0,
    13.0850,
    80.2750,
    NOW()
);
```

3. **Test RLS** - Log in as that user in your app and verify:
   - ✅ User can see their own catch logs
   - ❌ User cannot see other users' catch logs

---

## 📊 Step 5: Test Analytics Queries

### Prediction Statistics by Availability Level

```sql
SELECT 
    availability_level,
    COUNT(*) as total_predictions,
    AVG(probability_score) as avg_probability,
    ROUND(AVG(sst)::numeric, 2) as avg_sst,
    ROUND(AVG(wind_speed)::numeric, 2) as avg_wind_speed
FROM predictions
GROUP BY availability_level
ORDER BY 
    CASE availability_level
        WHEN 'High' THEN 1
        WHEN 'Medium' THEN 2
        WHEN 'Low' THEN 3
    END;
```

---

### Zone Performance Analytics

```sql
SELECT 
    z.grid_label,
    COUNT(p.id) as total_predictions,
    COUNT(CASE WHEN p.availability_level = 'High' THEN 1 END) as high_predictions,
    ROUND(AVG(p.probability_score)::numeric, 3) as avg_probability
FROM zones z
LEFT JOIN predictions p ON z.id = p.zone_id
GROUP BY z.id, z.grid_label
ORDER BY avg_probability DESC NULLS LAST;
```

---

## 🧰 Step 6: Test Constraints

### Test Unique Constraint on Zone Coordinates

```sql
-- This should FAIL (duplicate coordinates)
INSERT INTO zones (latitude, longitude, grid_label)
VALUES (13.0827, 80.2707, 'Duplicate Zone');
```

**Expected Result:** Error - violates unique constraint

---

### Test Check Constraint on Availability Level

```sql
-- This should FAIL (invalid availability level)
INSERT INTO predictions (zone_id, date, availability_level, probability_score)
VALUES (
    (SELECT id FROM zones LIMIT 1),
    CURRENT_DATE,
    'VeryHigh',  -- Invalid value
    0.9
);
```

**Expected Result:** Error - violates check constraint

---

### Test Check Constraint on Probability Score

```sql
-- This should FAIL (probability > 1)
INSERT INTO predictions (zone_id, date, availability_level, probability_score)
VALUES (
    (SELECT id FROM zones LIMIT 1),
    CURRENT_DATE + 1,
    'High',
    1.5  -- Invalid: must be 0-1
);
```

**Expected Result:** Error - violates check constraint

---

## 🔄 Step 7: Test Triggers

### Test Automatic User Creation Trigger

This trigger automatically creates a user profile when someone signs up via Supabase Auth.

**To test:**
1. Create a new user via Supabase Dashboard or your app's signup flow
2. Check if user profile was created:

```sql
SELECT id, name, language, created_at
FROM users
ORDER BY created_at DESC
LIMIT 5;
```

**Expected Result:** New user appears in the `users` table

---

## 🎯 Complete Test Checklist

Run through this checklist to ensure everything works:

- [ ] All 5 tables created successfully
- [ ] All indexes created (check with Test 6)
- [ ] RLS enabled on all tables (check with Test 2)
- [ ] RLS policies working correctly
- [ ] Sample zones inserted (4 zones)
- [ ] Sample predictions inserted (7 predictions)
- [ ] Foreign key constraints working
- [ ] Check constraints preventing invalid data
- [ ] Unique constraints preventing duplicates
- [ ] Triggers creating user profiles on signup
- [ ] Analytics queries returning correct results
- [ ] Can query predictions by zone
- [ ] Can query predictions by date
- [ ] Can filter by availability level

---

## 🐛 Troubleshooting

### Issue: "permission denied for table X"

**Solution:** RLS is blocking access. Make sure:
1. You're authenticated (logged in)
2. The RLS policy allows your action
3. For testing, you can temporarily disable RLS:
   ```sql
   ALTER TABLE table_name DISABLE ROW LEVEL SECURITY;
   ```

### Issue: "relation does not exist"

**Solution:** Schema not applied yet. Run migration script first.

### Issue: Foreign key constraint violation

**Solution:** Make sure referenced records exist:
- For `catch_logs`: User and zone must exist
- For `predictions`: Zone must exist
- For `feedback`: User and zone must exist

### Issue: Trigger not firing

**Solution:** Check if trigger exists:
```sql
SELECT * FROM information_schema.triggers 
WHERE trigger_name = 'on_auth_user_created';
```

---

## 📱 Testing from Your Mobile App

Once schema is verified, test from your React Native app:

### 1. Test Supabase Connection

```javascript
import { createClient } from '@supabase/supabase-js';

const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

// Test query
const { data, error } = await supabase
  .from('zones')
  .select('*');

console.log('Zones:', data);
```

### 2. Test User Authentication & Profile Creation

```javascript
// Sign up new user
const { data: authData, error: authError } = await supabase.auth.signUp({
  email: 'test@example.com',
  password: 'password123',
  options: {
    data: {
      name: 'Test Fisher',
      language: 'en'
    }
  }
});

// Check if user profile was created
const { data: profile } = await supabase
  .from('users')
  .select('*')
  .eq('id', authData.user.id)
  .single();

console.log('User profile:', profile);
```

### 3. Test Catch Log Insertion

```javascript
const { data, error } = await supabase
  .from('catch_logs')
  .insert({
    zone_id: 'zone-uuid-here',
    species: 'Mackerel',
    weight: 2.5,
    latitude: 13.0850,
    longitude: 80.2750,
    timestamp: new Date().toISOString()
  });
```

### 4. Test Predictions Query

```javascript
const { data, error } = await supabase
  .from('predictions')
  .select(`
    *,
    zones (
      grid_label,
      latitude,
      longitude
    )
  `)
  .eq('date', '2026-02-15')
  .eq('availability_level', 'High');

console.log('High availability predictions:', data);
```

---

## ✨ Next Steps

Once all tests pass:

1. ✅ Schema is production-ready
2. 🔄 Set up automated backups in Supabase
3. 📊 Create database functions for complex queries
4. 🔐 Review and refine RLS policies based on your app's needs
5. 📱 Integrate with your React Native mobile app
6. 🤖 Connect your ML model to insert predictions
7. 📈 Set up monitoring and analytics

---

## 📚 Additional Resources

- [Supabase RLS Documentation](https://supabase.com/docs/guides/auth/row-level-security)
- [PostgreSQL Constraints](https://www.postgresql.org/docs/current/ddl-constraints.html)
- [Supabase JavaScript Client](https://supabase.com/docs/reference/javascript/introduction)

---

**Need help?** Check the full test query file: `supabase/migrations/003_test_queries.sql`
