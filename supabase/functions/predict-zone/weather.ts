// Weather data fetching module using OpenWeather API
import { WeatherData } from './types.ts';

/**
 * Fetch current weather data from OpenWeather API
 * @param lat Latitude
 * @param lon Longitude
 * @returns Weather data including wind speed and pressure
 */
export async function fetchWeatherData(lat: number, lon: number): Promise<WeatherData> {
    const apiKey = Deno.env.get('OPENWEATHER_API_KEY');

    if (!apiKey) {
        console.warn('OPENWEATHER_API_KEY not set, using fallback values');
        return {
            wind_speed: 10,
            pressure: 1013,
            temperature: 28
        };
    }

    try {
        const url = `https://api.openweathermap.org/data/2.5/weather?lat=${lat}&lon=${lon}&appid=${apiKey}&units=metric`;

        const response = await fetch(url, {
            method: 'GET',
            headers: {
                'Accept': 'application/json'
            },
            signal: AbortSignal.timeout(5000) // 5 second timeout
        });

        if (!response.ok) {
            throw new Error(`OpenWeather API error: ${response.status}`);
        }

        const data = await response.json();

        return {
            wind_speed: Math.round(data.wind.speed * 3.6 * 10) / 10, // Convert m/s to km/h
            pressure: data.main.pressure,
            temperature: data.main.temp
        };
    } catch (error) {
        console.error('Error fetching weather data:', error);
        // Return fallback values
        return {
            wind_speed: 10,
            pressure: 1013,
            temperature: 28
        };
    }
}
