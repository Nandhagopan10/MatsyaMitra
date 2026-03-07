// Tide data fetching module
import { TideData } from './types.ts';

/**
 * Fetch current tide data
 * Uses WorldTides API (requires API key) or falls back to estimation
 * @param lat Latitude
 * @param lon Longitude
 * @returns Tide level and direction
 */
export async function fetchTideData(lat: number, lon: number): Promise<TideData> {
    const apiKey = Deno.env.get('WORLDTIDES_API_KEY');

    if (!apiKey) {
        console.warn('WORLDTIDES_API_KEY not set, using estimated tide data');
        return estimateTideData();
    }

    try {
        // WorldTides API endpoint
        const now = Math.floor(Date.now() / 1000); // Current time in Unix timestamp
        const url = `https://www.worldtides.info/api/v3?heights&lat=${lat}&lon=${lon}&key=${apiKey}&start=${now}&length=7200&step=3600`;

        const response = await fetch(url, {
            method: 'GET',
            headers: {
                'Accept': 'application/json'
            },
            signal: AbortSignal.timeout(5000)
        });

        if (!response.ok) {
            throw new Error(`WorldTides API error: ${response.status}`);
        }

        const data = await response.json();

        if (data.heights && data.heights.length >= 2) {
            const currentHeight = data.heights[0].height;
            const nextHeight = data.heights[1].height;

            // Determine tide direction
            let direction: 'rising' | 'falling' | 'high' | 'low';
            const diff = nextHeight - currentHeight;

            if (Math.abs(diff) < 0.1) {
                direction = currentHeight > 0 ? 'high' : 'low';
            } else {
                direction = diff > 0 ? 'rising' : 'falling';
            }

            return {
                tide_level: Math.round(currentHeight * 10) / 10,
                tide_direction: direction
            };
        }

        throw new Error('Invalid tide data response');

    } catch (error) {
        console.error('Error fetching tide data:', error);
        return estimateTideData();
    }
}

/**
 * Estimate tide data based on time of day
 * Tides follow a ~12.4 hour cycle (2 high tides and 2 low tides per day)
 */
function estimateTideData(): TideData {
    const now = new Date();
    const hours = now.getHours() + now.getMinutes() / 60;

    // Simple sinusoidal model: 2 cycles per day
    // High tides roughly at 6 AM and 6 PM
    const tidePhase = (hours / 12.4) * 2 * Math.PI;
    const tideLevel = Math.sin(tidePhase) * 1.5; // Amplitude of 1.5 meters

    // Determine direction based on derivative
    const nextPhase = ((hours + 1) / 12.4) * 2 * Math.PI;
    const nextLevel = Math.sin(nextPhase) * 1.5;

    let direction: 'rising' | 'falling' | 'high' | 'low';
    const diff = nextLevel - tideLevel;

    if (Math.abs(diff) < 0.1) {
        direction = tideLevel > 0 ? 'high' : 'low';
    } else {
        direction = diff > 0 ? 'rising' : 'falling';
    }

    return {
        tide_level: Math.round(tideLevel * 10) / 10,
        tide_direction: direction
    };
}
