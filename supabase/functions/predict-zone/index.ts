// Main Edge Function handler for predict-zone
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import { PredictionRequest, PredictionResponse, EnvironmentalData } from './types.ts';
import { fetchWeatherData } from './weather.ts';
import { fetchSSTData } from './sst.ts';
import { fetchTideData } from './tide.ts';
import { calculateMoonPhase } from './moon.ts';
import { calculatePrediction } from './predictor.ts';
import { findOrCreateZone, storePrediction } from './database.ts';

/**
 * CORS headers for cross-origin requests
 */
const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

/**
 * Main request handler
 */
serve(async (req) => {
    // Handle CORS preflight requests
    if (req.method === 'OPTIONS') {
        return new Response('ok', { headers: corsHeaders });
    }

    try {
        // Parse request body
        const requestData: PredictionRequest = await req.json();

        // Validate input
        const { latitude, longitude } = requestData;

        if (typeof latitude !== 'number' || typeof longitude !== 'number') {
            return new Response(
                JSON.stringify({ error: 'Invalid input: latitude and longitude must be numbers' }),
                {
                    status: 400,
                    headers: { ...corsHeaders, 'Content-Type': 'application/json' }
                }
            );
        }

        if (latitude < -90 || latitude > 90 || longitude < -180 || longitude > 180) {
            return new Response(
                JSON.stringify({ error: 'Invalid coordinates: latitude must be -90 to 90, longitude must be -180 to 180' }),
                {
                    status: 400,
                    headers: { ...corsHeaders, 'Content-Type': 'application/json' }
                }
            );
        }

        console.log(`Processing prediction request for coordinates: ${latitude}, ${longitude}`);

        // Fetch all environmental data in parallel for optimal performance
        const startTime = Date.now();

        const [weather, sst, tide, moon] = await Promise.all([
            fetchWeatherData(latitude, longitude),
            fetchSSTData(latitude, longitude),
            fetchTideData(latitude, longitude),
            calculateMoonPhase()
        ]);

        const fetchTime = Date.now() - startTime;
        console.log(`Environmental data fetched in ${fetchTime}ms`);

        // Combine environmental data
        const envData: EnvironmentalData = {
            weather,
            sst,
            tide,
            moon
        };

        // Calculate prediction
        const prediction = calculatePrediction(envData);

        console.log(`Prediction calculated: ${prediction.availability_level} (${prediction.probability_score})`);

        // Find or create zone
        const zone = await findOrCreateZone(latitude, longitude);

        console.log(`Zone identified: ${zone.id} (${zone.grid_label})`);

        // Store prediction in database
        const storedPrediction = await storePrediction({
            zone_id: zone.id,
            date: new Date().toISOString().split('T')[0],
            availability_level: prediction.availability_level,
            probability_score: prediction.probability_score,
            sst: sst.sst,
            wind_speed: weather.wind_speed,
            pressure: weather.pressure,
            tide: tide.tide_level,
            moon_phase: moon.phase_name
        });

        console.log(`Prediction stored with ID: ${storedPrediction.id}`);

        // Build response
        const response: PredictionResponse = {
            zone_id: zone.id,
            availability_level: prediction.availability_level,
            probability_score: prediction.probability_score,
            recommended_time_window: prediction.recommended_time_window,
            sst: sst.sst,
            wind_speed: weather.wind_speed,
            pressure: weather.pressure,
            tide: tide.tide_level,
            moon_phase: moon.phase_name
        };

        const totalTime = Date.now() - startTime;
        console.log(`Total processing time: ${totalTime}ms`);

        return new Response(
            JSON.stringify(response),
            {
                status: 200,
                headers: { ...corsHeaders, 'Content-Type': 'application/json' }
            }
        );

    } catch (error) {
        console.error('Error processing prediction request:', error);

        // Determine appropriate error status
        let status = 500;
        let errorMessage = 'Internal server error';

        if (error instanceof SyntaxError) {
            status = 400;
            errorMessage = 'Invalid JSON in request body';
        } else if (error.message.includes('Missing SUPABASE')) {
            status = 500;
            errorMessage = 'Server configuration error';
        } else if (error.message.includes('Database error')) {
            status = 503;
            errorMessage = 'Database unavailable';
        }

        return new Response(
            JSON.stringify({
                error: errorMessage,
                details: error.message
            }),
            {
                status,
                headers: { ...corsHeaders, 'Content-Type': 'application/json' }
            }
        );
    }
});
