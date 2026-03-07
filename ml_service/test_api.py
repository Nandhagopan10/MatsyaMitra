"""
Test script for the Fish Availability Prediction API

Tests the API endpoints and measures performance
"""

import requests
import json
import time
import sys

# API base URL (change for production)
BASE_URL = "http://localhost:8000"

def test_root_endpoint():
    """Test the root endpoint"""
    print("\n" + "="*60)
    print("TEST 1: Root Endpoint")
    print("="*60)
    
    try:
        response = requests.get(f"{BASE_URL}/")
        print(f"Status Code: {response.status_code}")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
        
        assert response.status_code == 200
        print("[PASS] Root endpoint test passed")
        return True
    except Exception as e:
        print(f"[FAIL] Error: {e}")
        return False

def test_health_endpoint():
    """Test the health check endpoint"""
    print("\n" + "="*60)
    print("TEST 2: Health Check Endpoint")
    print("="*60)
    
    try:
        response = requests.get(f"{BASE_URL}/health")
        print(f"Status Code: {response.status_code}")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
        
        assert response.status_code == 200
        assert response.json()['status'] == 'healthy'
        assert response.json()['model_loaded'] == True
        print("[PASS] Health check test passed")
        return True
    except Exception as e:
        print(f"[FAIL] Error: {e}")
        return False

def test_prediction_high_availability():
    """Test prediction with conditions favorable for high availability"""
    print("\n" + "="*60)
    print("TEST 3: Prediction - High Availability Conditions")
    print("="*60)
    
    data = {
        "sst": 28.0,           # Optimal SST
        "wind_speed": 8.0,     # Low wind
        "pressure": 1013.0,    # Normal pressure
        "tide": 1.5,           # Positive tide
        "moon_phase": "Full Moon"  # Full moon
    }
    
    try:
        start_time = time.time()
        response = requests.post(f"{BASE_URL}/predict", json=data)
        response_time = (time.time() - start_time) * 1000
        
        print(f"Status Code: {response.status_code}")
        print(f"Response Time: {response_time:.2f}ms")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
        
        assert response.status_code == 200
        result = response.json()
        assert 'availability_level' in result
        assert 'probability_score' in result
        assert 'confidence' in result
        assert response_time < 300, f"Response time {response_time}ms exceeds 300ms limit"
        
        print(f"[PASS] Prediction test passed (Response time: {response_time:.2f}ms)")
        return True
    except Exception as e:
        print(f"[FAIL] Error: {e}")
        return False

def test_prediction_low_availability():
    """Test prediction with conditions unfavorable for fishing"""
    print("\n" + "="*60)
    print("TEST 4: Prediction - Low Availability Conditions")
    print("="*60)
    
    data = {
        "sst": 15.0,           # Cold water
        "wind_speed": 35.0,    # High wind
        "pressure": 990.0,     # Low pressure
        "tide": -1.5,          # Negative tide
        "moon_phase": "First Quarter"
    }
    
    try:
        start_time = time.time()
        response = requests.post(f"{BASE_URL}/predict", json=data)
        response_time = (time.time() - start_time) * 1000
        
        print(f"Status Code: {response.status_code}")
        print(f"Response Time: {response_time:.2f}ms")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
        
        assert response.status_code == 200
        print(f"[PASS] Low availability test passed (Response time: {response_time:.2f}ms)")
        return True
    except Exception as e:
        print(f"[FAIL] Error: {e}")
        return False

def test_invalid_moon_phase():
    """Test with invalid moon phase"""
    print("\n" + "="*60)
    print("TEST 5: Invalid Moon Phase")
    print("="*60)
    
    data = {
        "sst": 28.0,
        "wind_speed": 10.0,
        "pressure": 1013.0,
        "tide": 1.0,
        "moon_phase": "Invalid Phase"
    }
    
    try:
        response = requests.post(f"{BASE_URL}/predict", json=data)
        print(f"Status Code: {response.status_code}")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
        
        assert response.status_code == 422  # Validation error
        print("[PASS] Invalid input correctly rejected")
        return True
    except Exception as e:
        print(f"[FAIL] Error: {e}")
        return False

def test_performance_benchmark():
    """Benchmark API performance with multiple requests"""
    print("\n" + "="*60)
    print("TEST 6: Performance Benchmark (10 requests)")
    print("="*60)
    
    data = {
        "sst": 27.5,
        "wind_speed": 12.0,
        "pressure": 1015.0,
        "tide": 0.8,
        "moon_phase": "Waxing Gibbous"
    }
    
    response_times = []
    
    try:
        for i in range(10):
            start_time = time.time()
            response = requests.post(f"{BASE_URL}/predict", json=data)
            response_time = (time.time() - start_time) * 1000
            response_times.append(response_time)
            
            assert response.status_code == 200
        
        avg_time = sum(response_times) / len(response_times)
        min_time = min(response_times)
        max_time = max(response_times)
        
        print(f"Average Response Time: {avg_time:.2f}ms")
        print(f"Min Response Time: {min_time:.2f}ms")
        print(f"Max Response Time: {max_time:.2f}ms")
        
        assert avg_time < 300, f"Average response time {avg_time}ms exceeds 300ms limit"
        
        print(f"[PASS] Performance benchmark passed")
        return True
    except Exception as e:
        print(f"[FAIL] Error: {e}")
        return False

def test_model_info():
    """Test model info endpoint"""
    print("\n" + "="*60)
    print("TEST 7: Model Info Endpoint")
    print("="*60)
    
    try:
        response = requests.get(f"{BASE_URL}/model/info")
        print(f"Status Code: {response.status_code}")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
        
        assert response.status_code == 200
        print("[PASS] Model info test passed")
        return True
    except Exception as e:
        print(f"[FAIL] Error: {e}")
        return False

def main():
    """Run all tests"""
    print("\n" + "="*60)
    print("FISH AVAILABILITY PREDICTION API TEST SUITE")
    print("="*60)
    print(f"Testing API at: {BASE_URL}")
    
    # Check if API is running
    try:
        requests.get(f"{BASE_URL}/health", timeout=2)
    except requests.exceptions.ConnectionError:
        print("\n[ERROR] API is not running!")
        print("Start the API with: uvicorn app:app --reload")
        sys.exit(1)
    
    results = []
    
    # Run tests
    results.append(("Root Endpoint", test_root_endpoint()))
    results.append(("Health Check", test_health_endpoint()))
    results.append(("High Availability Prediction", test_prediction_high_availability()))
    results.append(("Low Availability Prediction", test_prediction_low_availability()))
    results.append(("Invalid Input", test_invalid_moon_phase()))
    results.append(("Performance Benchmark", test_performance_benchmark()))
    results.append(("Model Info", test_model_info()))
    
    # Summary
    print("\n" + "="*60)
    print("TEST SUMMARY")
    print("="*60)
    
    passed = sum(1 for _, result in results if result)
    total = len(results)
    
    for name, result in results:
        status = "[PASS]" if result else "[FAIL]"
        print(f"{status} {name}")
    
    print(f"\nTotal: {passed}/{total} tests passed")
    
    if passed == total:
        print("\n[SUCCESS] All tests passed!")
        return 0
    else:
        print(f"\n[FAILURE] {total - passed} test(s) failed")
        return 1

if __name__ == "__main__":
    sys.exit(main())
