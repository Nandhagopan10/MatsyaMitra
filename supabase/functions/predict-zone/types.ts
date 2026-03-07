// TypeScript type definitions for predict-zone Edge Function

export interface PredictionRequest {
  latitude: number;
  longitude: number;
}

export interface PredictionResponse {
  zone_id: string;
  availability_level: 'High' | 'Medium' | 'Low';
  probability_score: number;
  recommended_time_window: string;
  sst: number;
  wind_speed: number;
  pressure: number;
  tide: number;
  moon_phase: string;
}

export interface WeatherData {
  wind_speed: number;
  pressure: number;
  temperature: number;
}

export interface SSTData {
  sst: number;
  source: string;
}

export interface TideData {
  tide_level: number;
  tide_direction: 'rising' | 'falling' | 'high' | 'low';
}

export interface MoonPhaseData {
  phase_name: string;
  illumination: number;
}

export interface Zone {
  id: string;
  latitude: number;
  longitude: number;
  grid_label: string;
}

export interface Prediction {
  id?: string;
  zone_id: string;
  date: string;
  availability_level: 'High' | 'Medium' | 'Low';
  probability_score: number;
  sst: number;
  wind_speed: number;
  pressure: number;
  tide: number;
  moon_phase: string;
}

export interface EnvironmentalData {
  weather: WeatherData;
  sst: SSTData;
  tide: TideData;
  moon: MoonPhaseData;
}

export interface PredictionFactors {
  sst_score: number;
  wind_score: number;
  moon_score: number;
  tide_score: number;
  time_score: number;
}
