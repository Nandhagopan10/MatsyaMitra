// ML Prediction logic module
import { EnvironmentalData, PredictionFactors } from './types.ts';

/**
 * Calculate fish availability prediction based on environmental factors
 * This is a rule-based algorithm that can be replaced with a trained ML model
 */
export function calculatePrediction(envData: EnvironmentalData) {
    const factors = calculateFactorScores(envData);

    // Weighted average of all factors
    const probability = (
        factors.sst_score * 0.30 +      // SST is most important
        factors.wind_score * 0.20 +     // Calm conditions preferred
        factors.moon_score * 0.20 +     // Moon phase affects fish behavior
        factors.tide_score * 0.15 +     // Tide movement
        factors.time_score * 0.15       // Time of day
    );

    // Determine availability level
    let availabilityLevel: 'High' | 'Medium' | 'Low';
    if (probability >= 0.7) {
        availabilityLevel = 'High';
    } else if (probability >= 0.4) {
        availabilityLevel = 'Medium';
    } else {
        availabilityLevel = 'Low';
    }

    // Calculate recommended time window
    const timeWindow = calculateRecommendedTimeWindow(factors.time_score);

    return {
        availability_level: availabilityLevel,
        probability_score: Math.round(probability * 100) / 100,
        recommended_time_window: timeWindow,
        factors: factors
    };
}

/**
 * Calculate individual factor scores (0-1 scale)
 */
function calculateFactorScores(envData: EnvironmentalData): PredictionFactors {
    return {
        sst_score: calculateSSTScore(envData.sst.sst),
        wind_score: calculateWindScore(envData.weather.wind_speed),
        moon_score: calculateMoonScore(envData.moon.phase_name),
        tide_score: calculateTideScore(envData.tide.tide_direction),
        time_score: calculateTimeScore()
    };
}

/**
 * SST Score: Optimal range is 24-30°C for most tropical/subtropical fish
 */
function calculateSSTScore(sst: number): number {
    if (sst >= 24 && sst <= 30) {
        return 1.0; // Optimal
    } else if (sst >= 20 && sst < 24) {
        return 0.7 + (sst - 20) * 0.075; // 0.7 to 1.0
    } else if (sst > 30 && sst <= 34) {
        return 1.0 - (sst - 30) * 0.075; // 1.0 to 0.7
    } else if (sst >= 15 && sst < 20) {
        return 0.4 + (sst - 15) * 0.06; // 0.4 to 0.7
    } else if (sst > 34 && sst <= 38) {
        return 0.7 - (sst - 34) * 0.075; // 0.7 to 0.4
    } else {
        return 0.2; // Too cold or too hot
    }
}

/**
 * Wind Score: Calm conditions (< 10 km/h) are best
 */
function calculateWindScore(windSpeed: number): number {
    if (windSpeed < 10) {
        return 1.0; // Calm
    } else if (windSpeed < 20) {
        return 1.0 - (windSpeed - 10) * 0.04; // 1.0 to 0.6
    } else if (windSpeed < 30) {
        return 0.6 - (windSpeed - 20) * 0.03; // 0.6 to 0.3
    } else {
        return 0.2; // Too windy
    }
}

/**
 * Moon Score: Full moon and new moon are best for fishing
 */
function calculateMoonScore(moonPhase: string): number {
    switch (moonPhase) {
        case 'Full Moon':
        case 'New Moon':
            return 1.0; // Peak activity
        case 'Waxing Gibbous':
        case 'Waning Gibbous':
            return 0.8;
        case 'First Quarter':
        case 'Last Quarter':
            return 0.5;
        case 'Waxing Crescent':
        case 'Waning Crescent':
            return 0.6;
        default:
            return 0.5;
    }
}

/**
 * Tide Score: Rising tide is generally better than falling
 */
function calculateTideScore(tideDirection: string): number {
    switch (tideDirection) {
        case 'rising':
            return 1.0; // Best
        case 'high':
            return 0.8; // Good
        case 'falling':
            return 0.7; // Decent
        case 'low':
            return 0.6; // Less ideal
        default:
            return 0.7;
    }
}

/**
 * Time Score: Dawn (4-7 AM) and dusk (5-8 PM) are peak fishing times
 */
function calculateTimeScore(): number {
    const now = new Date();
    const hours = now.getHours();

    // Dawn: 4-7 AM
    if (hours >= 4 && hours < 7) {
        return 1.0;
    }
    // Dusk: 5-8 PM (17-20)
    else if (hours >= 17 && hours < 20) {
        return 1.0;
    }
    // Early morning: 7-9 AM
    else if (hours >= 7 && hours < 9) {
        return 0.8;
    }
    // Late evening: 8-10 PM (20-22)
    else if (hours >= 20 && hours < 22) {
        return 0.8;
    }
    // Daytime: 9 AM - 5 PM
    else if (hours >= 9 && hours < 17) {
        return 0.5;
    }
    // Night: 10 PM - 4 AM
    else {
        return 0.3;
    }
}

/**
 * Calculate recommended time window based on current time
 */
function calculateRecommendedTimeWindow(timeScore: number): string {
    const now = new Date();
    const hours = now.getHours();

    // If currently in peak time, recommend current window
    if (timeScore >= 0.8) {
        if (hours >= 4 && hours < 7) {
            return '4:30 AM - 7:00 AM';
        } else if (hours >= 17 && hours < 20) {
            return '5:30 PM - 8:00 PM';
        }
    }

    // Otherwise, recommend next peak time
    if (hours < 4 || hours >= 20) {
        return '4:30 AM - 7:00 AM (Tomorrow)';
    } else if (hours >= 7 && hours < 17) {
        return '5:30 PM - 8:00 PM (Today)';
    } else {
        return '4:30 AM - 7:00 AM (Tomorrow)';
    }
}
