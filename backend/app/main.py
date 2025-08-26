from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.core.config import settings
from app.migrations.init_db import init_database
from app.api.v1 import auth, users, wines, orders, reviews, discounts, notifications, analytics, shipping, search, recommendations, push_notifications, chat, inventory

# Crear aplicación FastAPI
app = FastAPI(
    title=settings.APP_NAME,
    version=settings.APP_VERSION,
    description="API para gestión de vinos y e-commerce",
    docs_url="/docs",
    redoc_url="/redoc"
)

# Configurar CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Incluir routers
app.include_router(auth.router, prefix="/auth", tags=["Autenticación"])
app.include_router(users.router, prefix="/users", tags=["Usuarios"])
app.include_router(wines.router, prefix="/wines", tags=["Vinos"])
app.include_router(orders.router, prefix="/orders", tags=["Pedidos"])
app.include_router(reviews.router, prefix="/reviews", tags=["Reseñas"])
app.include_router(discounts.router, prefix="/discounts", tags=["Descuentos"])
app.include_router(notifications.router, prefix="/notifications", tags=["Notificaciones"])
app.include_router(analytics.router, prefix="/analytics", tags=["Analytics"])
app.include_router(shipping.router, prefix="/shipping", tags=["Envíos"])
app.include_router(search.router, prefix="/search", tags=["Búsqueda"])
app.include_router(recommendations.router, prefix="/recommendations", tags=["Recomendaciones"])
app.include_router(push_notifications.router, prefix="/push-notifications", tags=["Notificaciones Push"])
app.include_router(chat.router, prefix="/chat", tags=["Chat en Vivo"])
app.include_router(inventory.router, prefix="/inventory", tags=["Inventario"])

# Health check
@app.get("/health")
def health_check():
    return {"status": "healthy", "message": "WineTracker API funcionando correctamente"}

# Inicializar base de datos
@app.get("/init-db")
def initialize_database():
    """Inicializar base de datos con tablas y datos de prueba"""
    success = init_database()
    if success:
        return {"success": True, "message": "Base de datos inicializada"}
    else:
        return {"success": False, "message": "Error inicializando base de datos"}

# Inicializar base de datos simple
@app.get("/init-db-simple")
def initialize_database_simple():
    """Inicializar base de datos simple con tablas de chat"""
    from app.migrations.init_db_simple import init_database_simple
    success = init_database_simple()
    if success:
        return {"success": True, "message": "Base de datos simple inicializada"}
    else:
        return {"success": False, "message": "Error inicializando base de datos simple"}

# Test endpoint
@app.get("/test")
def test_endpoint():
    """Endpoint de prueba para verificar que la API funciona"""
    return {
        "message": "¡WineTracker API funcionando correctamente!",
        "structure": "Modular y profesional",
        "features": [
            "Autenticación JWT",
            "Gestión de vinos",
            "Sistema de pedidos",
            "Reseñas y calificaciones",
            "Sistema de descuentos",
            "Notificaciones y emails",
            "Dashboard de Analytics",
            "Sistema de Envíos",
            "Sistema de Búsqueda Avanzada",
            "Sistema de Recomendaciones",
            "Notificaciones Push en Tiempo Real",
            "Chat en Vivo - Soporte al Cliente",
            "Sistema de Inventario Profesional"
        ],
        "endpoints": {
            "auth": "/auth",
            "users": "/users",
            "wines": "/wines",
            "orders": "/orders",
            "reviews": "/reviews",
            "discounts": "/discounts",
            "notifications": "/notifications",
            "analytics": "/analytics",
            "shipping": "/shipping",
            "search": "/search",
            "recommendations": "/recommendations",
            "push_notifications": "/push-notifications",
            "chat": "/chat",
            "inventory": "/inventory"
        }
    }

# Test endpoint directo para chat
@app.get("/chat-test")
def test_chat_direct():
    """Test directo del chat"""
    return {"message": "Chat test directo funcionando"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000) 