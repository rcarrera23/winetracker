from datetime import datetime, date
from typing import Optional, List, Dict, Any
from pydantic import BaseModel

class SalesStats(BaseModel):
    """Estadísticas de ventas"""
    total_sales: float
    total_orders: int
    average_order_value: float
    total_customers: int
    conversion_rate: float

class RevenueStats(BaseModel):
    """Estadísticas de ingresos"""
    daily_revenue: float
    weekly_revenue: float
    monthly_revenue: float
    yearly_revenue: float
    revenue_growth: float

class ProductStats(BaseModel):
    """Estadísticas de productos"""
    total_products: int
    low_stock_products: int
    out_of_stock_products: int
    top_selling_products: List[Dict[str, Any]]
    category_distribution: Dict[str, int]

class CustomerStats(BaseModel):
    """Estadísticas de clientes"""
    total_customers: int
    new_customers_this_month: int
    active_customers: int
    customer_retention_rate: float
    top_customers: List[Dict[str, Any]]

class OrderStats(BaseModel):
    """Estadísticas de pedidos"""
    total_orders: int
    pending_orders: int
    completed_orders: int
    cancelled_orders: int
    average_processing_time: float

class TimeSeriesData(BaseModel):
    """Datos de series temporales"""
    date: date
    value: float
    label: str

class DashboardData(BaseModel):
    """Datos completos del dashboard"""
    sales_stats: SalesStats
    revenue_stats: RevenueStats
    product_stats: ProductStats
    customer_stats: CustomerStats
    order_stats: OrderStats
    revenue_chart: List[TimeSeriesData]
    sales_chart: List[TimeSeriesData]
    top_products: List[Dict[str, Any]]
    recent_orders: List[Dict[str, Any]]

class AnalyticsFilter(BaseModel):
    """Filtros para analytics"""
    start_date: Optional[date] = None
    end_date: Optional[date] = None
    category_id: Optional[str] = None
    customer_id: Optional[str] = None
    status: Optional[str] = None

class ExportRequest(BaseModel):
    """Solicitud de exportación"""
    report_type: str  # sales, revenue, products, customers
    format: str  # csv, pdf, excel
    filters: AnalyticsFilter 