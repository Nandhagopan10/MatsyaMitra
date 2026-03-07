// Moon phase calculation module
import { MoonPhaseData } from './types.ts';

/**
 * Calculate the current moon phase based on astronomical calculations
 * No API required - uses mathematical formula
 */
export async function calculateMoonPhase(): Promise<MoonPhaseData> {
    const now = new Date();

    // Calculate days since known new moon (Jan 6, 2000)
    const knownNewMoon = new Date('2000-01-06T18:14:00Z');
    const daysSinceKnownNewMoon = (now.getTime() - knownNewMoon.getTime()) / (1000 * 60 * 60 * 24);

    // Lunar cycle is approximately 29.53 days
    const lunarCycle = 29.53058867;

    // Calculate current position in lunar cycle (0-1)
    const phase = (daysSinceKnownNewMoon % lunarCycle) / lunarCycle;

    // Calculate illumination percentage
    const illumination = Math.abs(Math.cos(phase * 2 * Math.PI));

    // Determine phase name
    let phaseName: string;

    if (phase < 0.0625 || phase >= 0.9375) {
        phaseName = 'New Moon';
    } else if (phase < 0.1875) {
        phaseName = 'Waxing Crescent';
    } else if (phase < 0.3125) {
        phaseName = 'First Quarter';
    } else if (phase < 0.4375) {
        phaseName = 'Waxing Gibbous';
    } else if (phase < 0.5625) {
        phaseName = 'Full Moon';
    } else if (phase < 0.6875) {
        phaseName = 'Waning Gibbous';
    } else if (phase < 0.8125) {
        phaseName = 'Last Quarter';
    } else {
        phaseName = 'Waning Crescent';
    }

    return {
        phase_name: phaseName,
        illumination: Math.round(illumination * 100) / 100
    };
}
