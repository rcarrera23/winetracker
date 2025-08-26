from fastapi import APIRouter, HTTPException, Depends, status, Query
from typing import Optional, List
from datetime import date
from app.core.security import get_current_user
from app.services.analytics_service import AnalyticsService
from app.models.analytics import (
    SalesStats, RevenueStats, ProductStats, CustomerStats, 
    OrderStats, DashboardData, AnalyticsFilter, ExportRequest
)
from app.api.deps import get_current_admin_user

router = APIRouter()

@router.get("/dashboard", response_model=DashboardData)
def get_dashboard_data(
    start_date: Optional[date] = Query(None, description="Fecha de inicio"),
    end_date: Optional[date] = Query(None, description="Fecha de fin"),
    current_user: dict = Depends(get_current_admin_user)
):
    """Obtener datos completos del dashboard (solo admin)"""
    filters = AnalyticsFilter(start_date=start_date, end_date=end_date)
    dashboard_data = AnalyticsService.get_dashboard_data(filters)
    
    if not dashboard_data:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Error obteniendo datos del dashboard"
        )
    
    return dashboard_data

@router.get("/sales", response_model=SalesStats)
def get_sales_stats(
    start_date: Optional[date] = Query(None, description="Fecha de inicio"),
    end_date: Optional[date] = Query(None, description="Fecha de fin"),
    current_user: dict = Depends(get_current_admin_user)
):
    """Obtener estadísticas de ventas (solo admin)"""
    filters = AnalyticsFilter(start_date=start_date, end_date=end_date)
    sales_stats = AnalyticsService.get_sales_stats(filters)
    
    if not sales_stats:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Error obteniendo estadísticas de ventas"
        )
    
    return sales_stats

@router.get("/revenue", response_model=RevenueStats)
def get_revenue_stats(
    start_date: Optional[date] = Query(None, description="Fecha de inicio"),
    end_date: Optional[date] = Query(None, description="Fecha de fin"),
    current_user: dict = Depends(get_current_admin_user)
):
    """Obtener estadísticas de ingresos (solo admin)"""
    filters = AnalyticsFilter(start_date=start_date, end_date=end_date)
    revenue_stats = AnalyticsService.get_revenue_stats(filters)
    
    if not revenue_stats:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Error obteniendo estadísticas de ingresos"
        )
    
    return revenue_stats

@router.get("/products", response_model=ProductStats)
def get_product_stats(current_user: dict = Depends(get_current_admin_user)):
    """Obtener estadísticas de productos (solo admin)"""
    product_stats = AnalyticsService.get_product_stats()
    
    if not product_stats:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Error obteniendo estadísticas de productos"
        )
    
    return product_stats

@router.get("/customers", response_model=CustomerStats)
def get_customer_stats(current_user: dict = Depends(get_current_admin_user)):
    """Obtener estadísticas de clientes (solo admin)"""
    customer_stats = AnalyticsService.get_customer_stats()
    
    if not customer_stats:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Error obteniendo estadísticas de clientes"
        )
    
    return customer_stats

@router.get("/orders", response_model=OrderStats)
def get_order_stats(current_user: dict = Depends(get_current_admin_user)):
    """Obtener estadísticas de pedidos (solo admin)"""
    order_stats = AnalyticsService.get_order_stats()
    
    if not order_stats:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Error obteniendo estadísticas de pedidos"
        )
    
    return order_stats

@router.get("/revenue-chart")
def get_revenue_chart(
    days: int = Query(30, ge=1, le=365, description="Número de días"),
    current_user: dict = Depends(get_current_admin_user)
):
    """Obtener datos de ingresos para gráfico (solo admin)"""
    revenue_chart = AnalyticsService.get_revenue_chart(days)
    
    if not revenue_chart:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Error obteniendo datos de ingresos"
        )
    
    return {
        "success": True,
        "data": revenue_chart,
        "days": days
    }

@router.get("/top-products")
def get_top_products(current_user: dict = Depends(get_current_admin_user)):
    """Obtener productos más vendidos (solo admin)"""
    product_stats = AnalyticsService.get_product_stats()
    
    if not product_stats:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Error obteniendo productos más vendidos"
        )
    
    return {
        "success": True,
        "top_products": product_stats.top_selling_products
    }

@router.get("/top-customers")
def get_top_customers(current_user: dict = Depends(get_current_admin_user)):
    """Obtener clientes principales (solo admin)"""
    customer_stats = AnalyticsService.get_customer_stats()
    
    if not customer_stats:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Error obteniendo clientes principales"
        )
    
    return {
        "success": True,
        "top_customers": customer_stats.top_customers
    }

@router.get("/recent-orders")
def get_recent_orders(current_user: dict = Depends(get_current_admin_user)):
    """Obtener pedidos recientes (solo admin)"""
    dashboard_data = AnalyticsService.get_dashboard_data()
    
    if not dashboard_data:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Error obteniendo pedidos recientes"
        )
    
    return {
        "success": True,
        "recent_orders": dashboard_data.recent_orders
    }

@router.post("/export")
def export_analytics(
    export_request: ExportRequest,
    current_user: dict = Depends(get_current_admin_user)
):
    """Exportar datos de analytics (solo admin)"""
    # Por ahora solo simulamos la exportación
    # En una implementación real, aquí se generarían archivos CSV, PDF, etc.
    
    return {
        "success": True,
        "message": f"Reporte {export_request.report_type} exportado en formato {export_request.format}",
        "download_url": f"/exports/{export_request.report_type}_{export_request.format}.{export_request.format}",
        "filters": export_request.filters.dict()
    }

@router.get("/summary")
def get_analytics_summary(current_user: dict = Depends(get_current_admin_user)):
    """Obtener resumen rápido de analytics (solo admin)"""
    try:
        # Obtener estadísticas básicas
        sales_stats = AnalyticsService.get_sales_stats()
        revenue_stats = AnalyticsService.get_revenue_stats()
        order_stats = AnalyticsService.get_order_stats()
        
        if not all([sales_stats, revenue_stats, order_stats]):
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail="Error obteniendo resumen de analytics"
            )
        
        return {
            "success": True,
            "summary": {
                "total_sales": sales_stats.total_sales,
                "total_orders": sales_stats.total_orders,
                "daily_revenue": revenue_stats.daily_revenue,
                "monthly_revenue": revenue_stats.monthly_revenue,
                "revenue_growth": revenue_stats.revenue_growth,
                "pending_orders": order_stats.pending_orders,
                "conversion_rate": sales_stats.conversion_rate
            }
        }
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error obteniendo resumen: {str(e)}"
        )

@router.get("/test")
def test_analytics():
    """Endpoint de prueba para analytics"""
    return {"message": "Analytics router funcionando correctamente"} 