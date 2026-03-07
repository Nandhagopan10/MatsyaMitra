// Sea Surface Temperature data fetching module using NOAA ERDDAP
import { SSTData } from './types.ts';

/**
 * Fetch Sea Surface Temperature data from NOAA ERDDAP
 * @param lat Latitude
 * @param lon Longitude
 * @returns SST data in Celsius
 */
export async function fetchSSTData(lat: number, lon: number): Promise<SSTData> {
    try {
        // NOAA ERDDAP - Multi-scale Ultra-high Resolution (MUR) SST
        // This is a free, open-access dataset
        const baseUrl = 'https://coastwatch.pfeg.noaa.gov/erddap/griddap/jplMURSST41.json';

        // Get today's date in YYYY-MM-DD format
        const today = new Date().toISOString().split('T')[0];

        // Build query URL
        // Format: dataset.json?variable[(time)][(latitude)][(longitude)]
        const url = `${baseUrl}?analysed_sst[(${today}T09:00:00Z)][(${lat})][(${lon})]`;

        const response = await fetch(url, {
            method: 'GET',
            headers: {
                'Accept': 'application/json'
            },
            signal: AbortSignal.timeout(8000) // 8 second timeout
        });

        if (!response.ok) {
            throw new Error(`NOAA ERDDAP API error: ${response.status}`);
        }

        const data = await response.json();

        // Extract SST value from response
        // ERDDAP returns data in format: {table: {rows: [[time, lat, lon, sst]]}}
        if (data.table && data.table.rows && data.table.rows.length > 0) {
            const sstKelvin = data.table.rows[0][3]; // SST is in Kelvin
            const sstCelsius = sstKelvin - 273.15; // Convert to Celsius

            return {
                sst: Math.round(sstCelsius * 10) / 10,
                source: 'NOAA MUR SST'
            };
        }

        throw new Error('No SST data found in response');

    } catch (error) {
        console.error('Error fetching SST data:', error);

        // Fallback: estimate SST based on latitude
        // Tropical waters (0-23°): 26-30°C
        // Subtropical (23-35°): 20-26°C
        // Temperate (35-50°): 10-20°C
        const absLat = Math.abs(lat);
        let estimatedSST: number;

        if (absLat < 23) {
            estimatedSST = 28; // Tropical
        } else if (absLat < 35) {
            estimatedSST = 23; // Subtropical
        } else {
            estimatedSST = 15; // Temperate
        }

        return {
            sst: estimatedSST,
            source: 'Estimated (API unavailable)'
        };
    }
}
