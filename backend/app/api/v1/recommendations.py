from fastapi import APIRouter, HTTPException, Query
from app.services.recommendation_service import RecommendationService
from app.models.recommendation import RecommendationResponse

router = APIRouter()

@router.get("/similar/{wine_id}", response_model=RecommendationResponse)
def get_similar_wines(
    wine_id: str,
    limit: int = Query(6, ge=1, le=20, description="Cantidad de recomendaciones")
):
    """Obtener recomendaciones de vinos similares"""
    result = RecommendationService.get_similar_wines(wine_id, limit)
    if not result.similar_wines:
        raise HTTPException(status_code=404, detail="No se encontraron vinos similares")
    return result

@router.get("/test")
def test_recommendations():
    return {"message": "Recommendations router funcionando correctamente"}