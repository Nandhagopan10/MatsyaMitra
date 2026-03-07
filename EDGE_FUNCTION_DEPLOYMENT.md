# Deploying the predict-zone Edge Function

This guide walks you through deploying the `predict-zone` Edge Function to Supabase.

## Prerequisites

1. **Supabase CLI** installed
2. **API Keys** obtained (OpenWeather required, WorldTides optional)
3. **Supabase project** linked

---

## Step 1: Install Supabase CLI

### Windows (PowerShell)
```powershell
npm install -g supabase
```

### Verify Installation
```bash
supabase --version
```

---

## Step 2: Get API Keys

### OpenWeather API (Required)

1. Go to https://openweathermap.org/api
2. Sign up for a free account
3. Navigate to API Keys section
4. Copy your API key

**Free Tier Limits:**
- 60 calls/minute
- 1,000,000 calls/month

### WorldTides API (Optional)

1. Go to https://www.worldtides.info/developer
2. Sign up for a free account
3. Get your API key from dashboard

**Free Tier Limits:**
- 1,000 requests/month

> **Note:** If WorldTides API is not configured, the function will use a sinusoidal tide estimation model.

---

## Step 3: Login to Supabase

```bash
supabase login
```

This will open a browser window for authentication.

---

## Step 4: Link Your Project

```bash
cd "e:\Fishing ai - Copy\matsyamitra"
supabase link --project-ref pdtmukcdndsbzxlwhxcy
```

Enter your database password when prompted: `nandhan@2004`

---

## Step 5: Set Environment Variables

Set your API keys as Supabase secrets:

```bash
# Required: OpenWeather API Key
supabase secrets set OPENWEATHER_API_KEY=your_openweather_key_here

# Optional: WorldTides API Key
supabase secrets set WORLDTIDES_API_KEY=your_worldtides_key_here
```

> **Important:** Supabase automatically sets `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` for Edge Functions. You don't need to set these manually.

---

## Step 6: Deploy the Function

```bash
supabase functions deploy predict-zone
```

Expected output:
```
Deploying function predict-zone...
Function deployed successfully!
URL: https://pdtmukcdndsbzxlwhxcy.supabase.co/functions/v1/predict-zone
```

---

## Step 7: Test the Deployment

### Quick Test with curl

```bash
curl -X POST https://pdtmukcdndsbzxlwhxcy.supabase.co/functions/v1/predict-zone \
  -H "Authorization: Bearer sb_publishable_Pg0go1a-tmCfK06Qd_I2qA_DHeFUsMq" \
  -H "Content-Type: application/json" \
  -d "{\"latitude\": 13.0827, \"longitude\": 80.2707}"
```

### Test with Python Script

```bash
python test_edge_function.py
```

This runs a comprehensive test suite with multiple scenarios.

---

## Step 8: Verify Database Storage

1. Go to [Supabase Table Editor](https://supabase.com/dashboard/project/pdtmukcdndsbzxlwhxcy/editor)
2. Open the `predictions` table
3. Check for new prediction entries
4. Open the `zones` table
5. Verify corresponding zone entries exist

---

## Troubleshooting

### Function Deployment Fails

**Error:** `Failed to deploy function`

**Solution:**
```bash
# Check Supabase CLI version
supabase --version

# Update if needed
npm update -g supabase

# Try deploying again
supabase functions deploy predict-zone --no-verify-jwt
```

### API Key Not Working

**Error:** `OPENWEATHER_API_KEY not set`

**Solution:**
```bash
# List current secrets
supabase secrets list

# Set the key again
supabase secrets set OPENWEATHER_API_KEY=your_key_here

# Redeploy function
supabase functions deploy predict-zone
```

### Function Returns 500 Error

**Check function logs:**
```bash
supabase functions logs predict-zone
```

Common issues:
- API keys not set correctly
- Database connection issues
- Invalid coordinates in request

### Database Connection Error

**Error:** `Database error while creating zone`

**Solution:**
1. Verify database is accessible
2. Check RLS policies are correctly configured
3. Ensure service role key is set (auto-configured by Supabase)

---

## Monitoring

### View Function Logs

```bash
# Real-time logs
supabase functions logs predict-zone --follow

# Recent logs
supabase functions logs predict-zone --limit 50
```

### Check Function Status

```bash
supabase functions list
```

---

## Updating the Function

After making code changes:

```bash
# Redeploy
supabase functions deploy predict-zone

# Test again
python test_edge_function.py
```

---

## Environment Management

### List All Secrets

```bash
supabase secrets list
```

### Update a Secret

```bash
supabase secrets set OPENWEATHER_API_KEY=new_key_here
```

### Remove a Secret

```bash
supabase secrets unset WORLDTIDES_API_KEY
```

---

## Performance Optimization

### Enable Function Caching (Future)

Consider implementing caching for:
- Weather data (1 hour cache)
- SST data (6 hour cache)
- Tide data (1 hour cache)

This will reduce API calls and improve response time.

### Monitor API Usage

Track your API usage:
- **OpenWeather:** Check dashboard at https://home.openweathermap.org/api_keys
- **WorldTides:** Check usage at https://www.worldtides.info/account

---

## Security Best Practices

1. **Never commit API keys** to version control
2. **Use environment variables** for all secrets
3. **Rotate API keys** periodically
4. **Monitor function logs** for suspicious activity
5. **Set up rate limiting** if needed

---

## Next Steps

1. ✅ Deploy the function
2. ✅ Test with sample coordinates
3. ✅ Verify database storage
4. ✅ Monitor function logs
5. 🔄 Integrate with Flutter app
6. 🔄 Set up monitoring/alerting
7. 🔄 Implement caching layer

---

## Integration with Flutter App

Once deployed, use the function in your Flutter app:

```dart
import 'package:supabase_flutter/supabase_flutter.dart';

Future<Map<String, dynamic>> getPrediction(double lat, double lon) async {
  final response = await Supabase.instance.client.functions.invoke(
    'predict-zone',
    body: {
      'latitude': lat,
      'longitude': lon,
    },
  );
  
  return response.data;
}
```

---

## Support

- **Supabase Docs:** https://supabase.com/docs/guides/functions
- **Edge Functions Logs:** `supabase functions logs predict-zone`
- **Function README:** See `supabase/functions/predict-zone/README.md`

---

**Deployment Date:** 2026-02-15  
**Function Name:** predict-zone  
**Project:** MatsyaMitra
