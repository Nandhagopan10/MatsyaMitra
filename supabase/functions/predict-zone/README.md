# Predict Zone Edge Function

A Supabase Edge Function that predicts fish availability based on environmental factors including weather, sea surface temperature (SST), tide, and moon phase.

## Overview

This Edge Function accepts latitude/longitude coordinates and returns a comprehensive fish availability prediction with environmental data and recommended fishing times.

## API Endpoint

```
POST https://pdtmukcdndsbzxlwhxcy.supabase.co/functions/v1/predict-zone
```

## Request Format

```json
{
  "latitude": 13.0827,
  "longitude": 80.2707
}
```

### Parameters

- `latitude` (number, required): Latitude coordinate (-90 to 90)
- `longitude` (number, required): Longitude coordinate (-180 to 180)

## Response Format

```json
{
  "zone_id": "550e8400-e29b-41d4-a716-446655440000",
  "availability_level": "High",
  "probability_score": 0.82,
  "recommended_time_window": "4:30 AM - 7:00 AM",
  "sst": 28.4,
  "wind_speed": 9.2,
  "pressure": 1013.2,
  "tide": 1.3,
  "moon_phase": "Waxing Crescent"
}
```

### Response Fields

- `zone_id` (string): UUID of the fishing zone
- `availability_level` (string): "High", "Medium", or "Low"
- `probability_score` (number): Prediction confidence (0-1)
- `recommended_time_window` (string): Best fishing time window
- `sst` (number): Sea surface temperature in °C
- `wind_speed` (number): Wind speed in km/h
- `pressure` (number): Atmospheric pressure in hPa
- `tide` (number): Tide level in meters
- `moon_phase` (string): Current moon phase name

## Environment Variables

Set these in your Supabase Dashboard under Settings → Edge Functions:

```bash
OPENWEATHER_API_KEY=your_key_here          # Required
WORLDTIDES_API_KEY=your_key_here           # Optional (uses estimation if not set)
SUPABASE_URL=auto_set_by_supabase          # Auto-configured
SUPABASE_SERVICE_ROLE_KEY=auto_set         # Auto-configured
```

### Getting API Keys

1. **OpenWeather API** (Required)
   - Sign up at: https://openweathermap.org/api
   - Free tier: 60 calls/min, 1M calls/month
   - Get API key from dashboard

2. **WorldTides API** (Optional)
   - Sign up at: https://www.worldtides.info/developer
   - Free tier: 1000 requests/month
   - If not provided, tide data is estimated

## Deployment

### Prerequisites

Install Supabase CLI:
```bash
npm install -g supabase
```

### Deploy Function

```bash
# Navigate to project directory
cd "e:\Fishing ai - Copy\matsyamitra"

# Login to Supabase
supabase login

# Link to your project
supabase link --project-ref pdtmukcdndsbzxlwhxcy

# Set environment variables (do this first!)
supabase secrets set OPENWEATHER_API_KEY=your_key_here
supabase secrets set WORLDTIDES_API_KEY=your_key_here

# Deploy the function
supabase functions deploy predict-zone
```

## Testing

### Using curl

```bash
curl -X POST https://pdtmukcdndsbzxlwhxcy.supabase.co/functions/v1/predict-zone \
  -H "Authorization: Bearer YOUR_ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{"latitude": 13.0827, "longitude": 80.2707}'
```

### Using Python

```python
import requests

url = "https://pdtmukcdndsbzxlwhxcy.supabase.co/functions/v1/predict-zone"
headers = {
    "Authorization": "Bearer YOUR_ANON_KEY",
    "Content-Type": "application/json"
}
data = {
    "latitude": 13.0827,
    "longitude": 80.2707
}

response = requests.post(url, json=data, headers=headers)
print(response.json())
```

### Using JavaScript/TypeScript

```typescript
const response = await fetch(
  'https://pdtmukcdndsbzxlwhxcy.supabase.co/functions/v1/predict-zone',
  {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${SUPABASE_ANON_KEY}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
      latitude: 13.0827,
      longitude: 80.2707
    })
  }
);

const prediction = await response.json();
console.log(prediction);
```

## How It Works

### 1. Data Collection (Parallel)

The function fetches environmental data from multiple sources simultaneously:

- **Weather**: OpenWeather API (wind speed, pressure)
- **SST**: NOAA ERDDAP (sea surface temperature)
- **Tide**: WorldTides API or estimation
- **Moon**: Astronomical calculation (no API needed)

### 2. Prediction Algorithm

Uses a weighted scoring system based on:

- **SST Score (30%)**: Optimal range 24-30°C
- **Wind Score (20%)**: Calm conditions preferred (<10 km/h)
- **Moon Score (20%)**: Full/new moon = peak activity
- **Tide Score (15%)**: Rising tide preferred
- **Time Score (15%)**: Dawn/dusk = best times

### 3. Database Storage

- Finds or creates zone within 5.5km radius
- Stores/updates prediction for today's date
- Returns complete prediction data

## Error Handling

### HTTP Status Codes

- `200`: Success
- `400`: Invalid request (bad coordinates, missing parameters)
- `500`: Server error (configuration issue)
- `503`: Database unavailable

### Error Response

```json
{
  "error": "Error message",
  "details": "Detailed error information"
}
```

## Performance

- **Average latency**: 1-3 seconds
- **Parallel API calls**: All data sources fetched simultaneously
- **Timeout protection**: 5-8 second timeouts on external APIs
- **Graceful degradation**: Falls back to estimates if APIs fail

## Limitations

- Free API tier rate limits apply
- SST data may be 1-2 days old
- Tide estimation used if WorldTides API not configured
- Prediction algorithm is rule-based (can be replaced with ML model)

## Future Enhancements

1. **ML Model Integration**: Replace rule-based logic with trained model
2. **Caching**: Cache environmental data for 1 hour
3. **Batch Predictions**: Accept multiple coordinates
4. **Historical Analysis**: Compare predictions with actual catch data

## File Structure

```
supabase/functions/predict-zone/
├── index.ts          # Main handler
├── types.ts          # TypeScript definitions
├── weather.ts        # OpenWeather integration
├── sst.ts           # NOAA SST integration
├── tide.ts          # Tide data fetching
├── moon.ts          # Moon phase calculation
├── predictor.ts     # Prediction algorithm
├── database.ts      # Database operations
├── .env.example     # Environment template
└── README.md        # This file
```

## Support

For issues or questions:
- Check Supabase logs: `supabase functions logs predict-zone`
- Review error responses for details
- Verify environment variables are set correctly

## License

Part of the MatsyaMitra fish availability prediction application.
