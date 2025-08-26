from fastapi import HTTPException, Request
from fastapi.responses import JSONResponse
from typing import Union
import logging

# Configurar logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class ErrorHandler:
    """Manejador centralizado de errores"""
    
    @staticmethod
    def handle_database_error(error: Exception) -> JSONResponse:
        """Manejar errores de base de datos"""
        logger.error(f"Error de base de datos: {str(error)}")
        return JSONResponse(
            status_code=500,
            content={
                "success": False,
                "error": "Error interno de base de datos",
                "detail": "Por favor, inténtalo de nuevo más tarde"
            }
        )
    
    @staticmethod
    def handle_validation_error(error: Exception) -> JSONResponse:
        """Manejar errores de validación"""
        logger.warning(f"Error de validación: {str(error)}")
        return JSONResponse(
            status_code=400,
            content={
                "success": False,
                "error": "Datos inválidos",
                "detail": str(error)
            }
        )
    
    @staticmethod
    def handle_authentication_error(error: Exception) -> JSONResponse:
        """Manejar errores de autenticación"""
        logger.warning(f"Error de autenticación: {str(error)}")
        return JSONResponse(
            status_code=401,
            content={
                "success": False,
                "error": "Error de autenticación",
                "detail": "Token inválido o expirado"
            }
        )
    
    @staticmethod
    def handle_authorization_error(error: Exception) -> JSONResponse:
        """Manejar errores de autorización"""
        logger.warning(f"Error de autorización: {str(error)}")
        return JSONResponse(
            status_code=403,
            content={
                "success": False,
                "error": "Acceso denegado",
                "detail": "No tienes permisos para realizar esta acción"
            }
        )
    
    @staticmethod
    def handle_not_found_error(error: Exception) -> JSONResponse:
        """Manejar errores de recurso no encontrado"""
        logger.info(f"Recurso no encontrado: {str(error)}")
        return JSONResponse(
            status_code=404,
            content={
                "success": False,
                "error": "Recurso no encontrado",
                "detail": str(error)
            }
        )
    
    @staticmethod
    def handle_generic_error(error: Exception) -> JSONResponse:
        """Manejar errores genéricos"""
        logger.error(f"Error genérico: {str(error)}")
        return JSONResponse(
            status_code=500,
            content={
                "success": False,
                "error": "Error interno del servidor",
                "detail": "Ha ocurrido un error inesperado"
            }
        )

def create_error_response(error: Exception) -> JSONResponse:
    """Crear respuesta de error basada en el tipo de excepción"""
    error_type = type(error).__name__
    
    if "database" in str(error).lower() or "connection" in str(error).lower():
        return ErrorHandler.handle_database_error(error)
    elif "validation" in str(error).lower() or "value" in str(error).lower():
        return ErrorHandler.handle_validation_error(error)
    elif "token" in str(error).lower() or "authentication" in str(error).lower():
        return ErrorHandler.handle_authentication_error(error)
    elif "permission" in str(error).lower() or "forbidden" in str(error).lower():
        return ErrorHandler.handle_authorization_error(error)
    elif "not found" in str(error).lower() or "404" in str(error).lower():
        return ErrorHandler.handle_not_found_error(error)
    else:
        return ErrorHandler.handle_generic_error(error) 