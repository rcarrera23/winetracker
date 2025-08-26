#!/usr/bin/env python3
"""
Cliente de prueba para WebSocket del chat
"""
import asyncio
import websockets
import json
import sys

async def test_websocket_client():
    """Cliente de prueba para WebSocket"""
    
    # Configuración
    session_id = "cd69a939-abdd-4add-9b42-26da3f83f2d9"
    user_id = "48a4f563-4115-410c-957b-6070b1a1e7f3"
    token = "test-token"
    
    # URL del WebSocket
    uri = f"ws://localhost:8000/chat/ws/{session_id}?user_id={user_id}&token={token}"
    
    print(f"🔌 Conectando a WebSocket: {uri}")
    
    try:
        async with websockets.connect(uri) as websocket:
            print("✅ Conectado al WebSocket")
            
            # Escuchar mensajes entrantes
            async def receive_messages():
                try:
                    while True:
                        message = await websocket.recv()
                        data = json.loads(message)
                        print(f"📨 Mensaje recibido: {data}")
                except websockets.exceptions.ConnectionClosed:
                    print("❌ Conexión WebSocket cerrada")
            
            # Enviar mensajes
            async def send_messages():
                try:
                    # Enviar mensaje de prueba
                    test_message = {
                        "content": "Hello from WebSocket client!",
                        "metadata": {"client": "test"}
                    }
                    await websocket.send(json.dumps(test_message))
                    print("📤 Mensaje enviado")
                    
                    # Esperar un poco y enviar otro mensaje
                    await asyncio.sleep(2)
                    
                    test_message2 = {
                        "content": "This is a second test message",
                        "metadata": {"client": "test"}
                    }
                    await websocket.send(json.dumps(test_message2))
                    print("📤 Segundo mensaje enviado")
                    
                    # Mantener la conexión abierta por un tiempo
                    await asyncio.sleep(10)
                    
                except Exception as e:
                    print(f"❌ Error enviando mensaje: {e}")
            
            # Ejecutar ambas tareas
            await asyncio.gather(
                receive_messages(),
                send_messages()
            )
            
    except Exception as e:
        print(f"❌ Error conectando al WebSocket: {e}")

if __name__ == "__main__":
    print("🚀 Iniciando cliente de prueba WebSocket...")
    asyncio.run(test_websocket_client()) 