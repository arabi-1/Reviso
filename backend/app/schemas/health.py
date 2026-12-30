from pydantic import BaseModel


class HealthResponse(BaseModel):
    """Schema for the API health check response."""

    status: str
    service: str
    environment: str
