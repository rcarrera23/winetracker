from fastapi import APIRouter, HTTPException, Depends, status, Query
from typing import Optional, List
from app.core.security import get_current_user
from app.services.review_service import ReviewService
from app.schemas.review import ReviewCreate, ReviewUpdate, ReviewResponse, ReviewListResponse, ReviewStats

router = APIRouter()

@router.get("/wine/{wine_id}", response_model=ReviewListResponse)
def get_wine_reviews(
    wine_id: str,
    page: int = Query(1, ge=1, description="Número de página"),
    limit: int = Query(20, ge=1, le=100, description="Elementos por página")
):
    """Obtener reseñas de un vino"""
    result = ReviewService.get_wine_reviews(wine_id, page, limit)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=result["error"]
        )
    
    return ReviewListResponse(
        reviews=result["reviews"],
        total=result["total"],
        page=result["page"],
        limit=result["limit"],
        average_rating=result["average_rating"],
        rating_distribution=result["rating_distribution"]
    )

@router.get("/wine/{wine_id}/stats", response_model=ReviewStats)
def get_wine_review_stats(wine_id: str):
    """Obtener estadísticas de reseñas de un vino"""
    result = ReviewService.get_review_stats(wine_id)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=result["error"]
        )
    
    return ReviewStats(
        total_reviews=result["total_reviews"],
        average_rating=result["average_rating"],
        rating_distribution={},  # Se podría implementar distribución detallada
        verified_purchases=result["verified_purchases"],
        pending_approval=result["pending_approval"]
    )

@router.post("/", response_model=dict)
def create_review(
    review_data: ReviewCreate,
    current_user: dict = Depends(get_current_user)
):
    """Crear una nueva reseña"""
    result = ReviewService.create_review(current_user["sub"], review_data)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    
    return {
        "message": "Reseña creada exitosamente",
        "review_id": result["review_id"],
        "is_verified_purchase": result["is_verified_purchase"]
    }

@router.get("/{review_id}", response_model=ReviewResponse)
def get_review(review_id: str):
    """Obtener reseña por ID"""
    review = ReviewService.get_review_by_id(review_id)
    if not review:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Reseña no encontrada"
        )
    return review

@router.put("/{review_id}", response_model=dict)
def update_review(
    review_id: str,
    review_data: ReviewUpdate,
    current_user: dict = Depends(get_current_user)
):
    """Actualizar reseña"""
    result = ReviewService.update_review(review_id, current_user["sub"], review_data)
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Reseña actualizada exitosamente"}

@router.delete("/{review_id}", response_model=dict)
def delete_review(
    review_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Eliminar reseña"""
    result = ReviewService.delete_review(review_id, current_user["sub"])
    if not result["success"]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=result["error"]
        )
    return {"message": "Reseña eliminada exitosamente"}

@router.get("/user/me", response_model=List[ReviewResponse])
def get_user_reviews(
    current_user: dict = Depends(get_current_user),
    page: int = Query(1, ge=1, description="Número de página"),
    limit: int = Query(20, ge=1, le=100, description="Elementos por página")
):
    """Obtener reseñas del usuario actual"""
    # Implementar lógica para obtener reseñas del usuario
    return []

@router.get("/test")
def test_reviews():
    """Endpoint de prueba para reseñas"""
    return {"message": "Reviews router funcionando correctamente"} 