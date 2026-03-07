// Database operations module
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.39.3';
import { Zone, Prediction } from './types.ts';

/**
 * Initialize Supabase client with service role key
 */
function getSupabaseClient() {
    const supabaseUrl = Deno.env.get('SUPABASE_URL');
    const supabaseKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');

    if (!supabaseUrl || !supabaseKey) {
        throw new Error('Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY environment variables');
    }

    return createClient(supabaseUrl, supabaseKey);
}

/**
 * Find existing zone or create new one based on coordinates
 * Searches within 0.05 degree radius (~5.5 km)
 */
export async function findOrCreateZone(lat: number, lon: number): Promise<Zone> {
    const supabase = getSupabaseClient();

    // Search for existing zone within radius
    const { data: existingZones, error: searchError } = await supabase
        .from('zones')
        .select('*')
        .gte('latitude', lat - 0.05)
        .lte('latitude', lat + 0.05)
        .gte('longitude', lon - 0.05)
        .lte('longitude', lon + 0.05)
        .limit(1);

    if (searchError) {
        console.error('Error searching for zones:', searchError);
        throw new Error('Database error while searching for zones');
    }

    // If zone exists, return it
    if (existingZones && existingZones.length > 0) {
        return existingZones[0] as Zone;
    }

    // Create new zone
    const gridLabel = generateGridLabel(lat, lon);

    const { data: newZone, error: createError } = await supabase
        .from('zones')
        .insert({
            latitude: lat,
            longitude: lon,
            grid_label: gridLabel
        })
        .select()
        .single();

    if (createError) {
        console.error('Error creating zone:', createError);
        throw new Error('Database error while creating zone');
    }

    return newZone as Zone;
}

/**
 * Store prediction in database
 * Updates if prediction exists for today, otherwise inserts new
 */
export async function storePrediction(prediction: Prediction): Promise<Prediction> {
    const supabase = getSupabaseClient();

    const today = new Date().toISOString().split('T')[0];

    // Check if prediction exists for this zone and date
    const { data: existing } = await supabase
        .from('predictions')
        .select('id')
        .eq('zone_id', prediction.zone_id)
        .eq('date', today)
        .single();

    if (existing) {
        // Update existing prediction
        const { data: updated, error: updateError } = await supabase
            .from('predictions')
            .update({
                availability_level: prediction.availability_level,
                probability_score: prediction.probability_score,
                sst: prediction.sst,
                wind_speed: prediction.wind_speed,
                pressure: prediction.pressure,
                tide: prediction.tide,
                moon_phase: prediction.moon_phase
            })
            .eq('id', existing.id)
            .select()
            .single();

        if (updateError) {
            console.error('Error updating prediction:', updateError);
            throw new Error('Database error while updating prediction');
        }

        return updated as Prediction;
    } else {
        // Insert new prediction
        const { data: inserted, error: insertError } = await supabase
            .from('predictions')
            .insert({
                zone_id: prediction.zone_id,
                date: today,
                availability_level: prediction.availability_level,
                probability_score: prediction.probability_score,
                sst: prediction.sst,
                wind_speed: prediction.wind_speed,
                pressure: prediction.pressure,
                tide: prediction.tide,
                moon_phase: prediction.moon_phase
            })
            .select()
            .single();

        if (insertError) {
            console.error('Error inserting prediction:', insertError);
            throw new Error('Database error while inserting prediction');
        }

        return inserted as Prediction;
    }
}

/**
 * Generate grid label for a zone based on coordinates
 * Format: "N13.08_E80.27" or "S13.08_W80.27"
 */
function generateGridLabel(lat: number, lon: number): string {
    const latDir = lat >= 0 ? 'N' : 'S';
    const lonDir = lon >= 0 ? 'E' : 'W';
    const latAbs = Math.abs(lat).toFixed(2);
    const lonAbs = Math.abs(lon).toFixed(2);

    return `${latDir}${latAbs}_${lonDir}${lonAbs}`;
}
