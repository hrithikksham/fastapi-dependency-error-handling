import pytest
from fastapi import FastAPI, Depends
from fastapi.testclient import TestClient

# --- Setup ---
def dep_fails():
    raise ValueError("Crucial dependency failed")

# --- Tests ---

def test_req1_production_json_structure():
    """
    Requirement: Production 500s must be JSON `{"error": "Internal Dependency Error"}`
    and include the tracking header.
    """
    app = FastAPI(debug=False)

    @app.get("/prod")
    def route(dep = Depends(dep_fails)):
        return {"ok": True}

    client = TestClient(app, raise_server_exceptions=False)
    response = client.get("/prod")
    
    assert response.status_code == 500
    
    # This will FAIL on base (Base returns text/plain, we want JSON)
    assert response.headers["content-type"] == "application/json"
    assert response.json() == {"error": "Internal Dependency Error"}
    
    # This will FAIL on base (Header won't exist)
    assert response.headers.get("X-Dependency-Error") == "true"

def test_req2_debug_json_structure():
    """
    Requirement: Debug 500s must be JSON `{"error": "Type", "message": "..."}`.
    """
    app = FastAPI(debug=True)

    @app.get("/debug")
    def route(dep = Depends(dep_fails)):
        return {"ok": True}

    client = TestClient(app, raise_server_exceptions=False)
    response = client.get("/debug")
    
    assert response.status_code == 500
    
    # This will FAIL on base
    data = response.json()
    assert data["error"] == "ValueError"
    assert data["message"] == "Crucial dependency failed"
    assert response.headers.get("X-Dependency-Error") == "true"