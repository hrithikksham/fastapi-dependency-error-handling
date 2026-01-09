# Problem: Structured Dependency Error Handling

## Context
FastAPI's default behavior for unhandled dependency exceptions (like `ValueError` raised inside a `Depends` function) is to return a plain text "Internal Server Error" with a 500 status code. This behavior is problematic for frontend clients and automated monitoring systems that rely on structured JSON responses to parse errors reliably.

The goal is to implement a global exception handling strategy that standardizes these failures into a predictable JSON envelope.

## Requirements

Implement a solution that intercepts exceptions raised within dependencies and returns responses adhering to the following specifications:

### 1. Structured JSON Responses (Production)
* **Scenario:** A dependency raises a generic exception (e.g., `ValueError`, `TypeError`) when the application is running in **production mode** (`debug=False`).
* **Requirement:** The API MUST return a JSON object with the exact structure: `{"error": "Internal Dependency Error"}`.
* **Constraints:**
    * The HTTP status code MUST be **500**.
    * The response `Content-Type` header MUST be `application/json`.
    * No internal error details (message, traceback, or exception type) may be exposed in the response body.

### 2. Structured JSON Responses (Debug)
* **Scenario:** A dependency raises an exception when the application is running in **debug mode** (`debug=True`).
* **Requirement:** The API MUST return a JSON object containing specific error details to aid development:
    ```json
    {
      "error": "ExceptionClassName",
      "message": "The original string representation of the exception"
    }
    ```
* **Constraint:** The HTTP status code MUST be **500**.

### 3. Error Tracking Header
* **Scenario:** Any exception occurs within a dependency (whether in debug or production).
* **Requirement:** The response MUST include a custom header `X-Dependency-Error: true` to allow load balancers or proxies to specifically track these dependency-level failures.

## Testing Contract
* The test suite uses `TestClient(app, raise_server_exceptions=False)` to verify the actual HTTP response received by the client.
* Your solution must strictly override the default server error handler to match this schema; relying on default Starlette behavior is insufficient.