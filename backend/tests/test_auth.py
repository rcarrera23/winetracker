import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_health_check():
    """Test del endpoint de health check"""
    response = client.get("/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "healthy"
    assert "WineTracker API" in data["message"]

def test_register_user():
    """Test de registro de usuario"""
    user_data = {
        "email": "test@example.com",
        "password": "test123",
        "first_name": "Test",
        "last_name": "User",
        "role": "customer"
    }
    response = client.post("/auth/register", json=user_data)
    assert response.status_code == 200
    data = response.json()
    assert "message" in data
    assert "user_id" in data

def test_login_user():
    """Test de login de usuario"""
    login_data = {
        "email": "test@example.com",
        "password": "test123"
    }
    response = client.post("/auth/login", json=login_data)
    assert response.status_code == 200
    data = response.json()
    assert "access_token" in data
    assert "refresh_token" in data
    assert data["token_type"] == "bearer"

def test_get_wines():
    """Test de obtención de vinos"""
    response = client.get("/wines/")
    assert response.status_code == 200
    data = response.json()
    assert "wines" in data
    assert isinstance(data["wines"], list)

def test_get_wine_by_id():
    """Test de obtención de vino por ID"""
    # Primero obtener la lista de vinos
    wines_response = client.get("/wines/")
    wines_data = wines_response.json()
    
    if wines_data["wines"]:
        wine_id = wines_data["wines"][0]["id"]
        response = client.get(f"/wines/{wine_id}")
        assert response.status_code == 200
        data = response.json()
        assert data["id"] == wine_id

def test_create_review_without_auth():
    """Test de crear reseña sin autenticación (debe fallar)"""
    review_data = {
        "wine_id": "test-wine-id",
        "rating": 5,
        "comment": "Test review"
    }
    response = client.post("/reviews/", json=review_data)
    assert response.status_code == 401  # Unauthorized

def test_admin_login():
    """Test de login de admin"""
    login_data = {
        "email": "admin@winetracker.com",
        "password": "admin123"
    }
    response = client.post("/auth/login", json=login_data)
    assert response.status_code == 200
    data = response.json()
    assert "access_token" in data
    assert data["user"]["role"] == "admin"

def test_get_coupons_without_auth():
    """Test de obtener cupones sin autenticación (debe fallar)"""
    response = client.get("/discounts/coupons/")
    assert response.status_code == 401  # Unauthorized

def test_get_promotions():
    """Test de obtener promociones (público)"""
    response = client.get("/discounts/promotions/")
    assert response.status_code == 200
    data = response.json()
    assert isinstance(data, list)

if __name__ == "__main__":
    pytest.main([__file__]) 