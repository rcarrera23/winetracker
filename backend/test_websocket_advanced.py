#!/usr/bin/env python3
"""
Cliente de prueba avanzado para WebSocket del chat
"""
import asyncio
import websockets
import json
import sys
import time
from datetime import datetime

class AdvancedWebSocketClient:
    """Cliente WebSocket avanzado para pruebas"""
    
    def __init__(self, session_id, user_id, token="test-token"):
        self.session_id = session_id
        self.user_id = user_id
        self.token = token
        self.websocket = None
        self.connected = False
        
    async def connect(self):
        """Conectar al WebSocket"""
        uri = f"ws://localhost:8000/chat/ws/{self.session_id}?user_id={self.user_id}&token={self.token}"
        print(f"🔌 Conectando a: {uri}")
        
        try:
            self.websocket = await websockets.connect(uri)
            self.connected = True
            print("✅ Conectado al WebSocket")
            return True
        except Exception as e:
            print(f"❌ Error conectando: {e}")
            return False
    
    async def disconnect(self):
        """Desconectar del WebSocket"""
        if self.websocket:
            await self.websocket.close()
            self.connected = False
            print("❌ Desconectado del WebSocket")
    
    async def send_message(self, content, metadata=None):
        """Enviar mensaje"""
        if not self.connected:
            print("❌ No conectado")
            return False
        
        try:
            message = {
                "content": content,
                "metadata": metadata or {}
            }
            await self.websocket.send(json.dumps(message))
            print(f"📤 Mensaje enviado: {content[:50]}...")
            return True
        except Exception as e:
            print(f"❌ Error enviando mensaje: {e}")
            return False
    
    async def receive_messages(self, duration=30):
        """Recibir mensajes por un tiempo específico"""
        if not self.connected:
            print("❌ No conectado")
            return
        
        print(f"📨 Escuchando mensajes por {duration} segundos...")
        start_time = time.time()
        
        try:
            while time.time() - start_time < duration:
                try:
                    message = await asyncio.wait_for(self.websocket.recv(), timeout=1.0)
                    data = json.loads(message)
                    self.print_message(data)
                except asyncio.TimeoutError:
                    continue
                except websockets.exceptions.ConnectionClosed:
                    print("❌ Conexión cerrada")
                    break
        except Exception as e:
            print(f"❌ Error recibiendo mensajes: {e}")
    
    def print_message(self, data):
        """Imprimir mensaje formateado"""
        msg_type = data.get("type", "unknown")
        timestamp = data.get("timestamp", "")
        
        if msg_type == "system":
            print(f"🔧 SISTEMA: {data.get('message', '')}")
        elif msg_type == "chat_message":
            sender_type = data.get("sender_type", "unknown")
            content = data.get("content", "")
            sender_id = data.get("sender_id", "")
            
            if sender_type == "user":
                print(f"👤 USUARIO ({sender_id[:8]}): {content}")
            elif sender_type == "agent":
                print(f"🤖 AGENTE ({sender_id[:8]}): {content}")
            else:
                print(f"❓ DESCONOCIDO: {content}")
        elif msg_type == "system_message":
            print(f"📢 SISTEMA: {data.get('message', '')}")
        elif msg_type == "session_status_change":
            print(f"🔄 ESTADO: {data.get('status', '')}")
        elif msg_type == "error":
            print(f"❌ ERROR: {data.get('message', '')}")
        else:
            print(f"❓ TIPO DESCONOCIDO ({msg_type}): {data}")

async def test_basic_chat():
    """Prueba básica de chat"""
    print("\n" + "="*50)
    print("🚀 PRUEBA BÁSICA DE CHAT")
    print("="*50)
    
    client = AdvancedWebSocketClient(
        session_id="cd69a939-abdd-4add-9b42-26da3f83f2d9",
        user_id="48a4f563-4115-410c-957b-6070b1a1e7f3"
    )
    
    if await client.connect():
        # Enviar algunos mensajes
        await client.send_message("Hola, este es un mensaje de prueba")
        await asyncio.sleep(1)
        await client.send_message("¿Cómo estás?")
        await asyncio.sleep(1)
        await client.send_message("Esperando respuesta...")
        
        # Escuchar mensajes por 10 segundos
        await client.receive_messages(10)
        
        await client.disconnect()

async def test_agent_interaction():
    """Prueba de interacción con agente"""
    print("\n" + "="*50)
    print("🤖 PRUEBA DE INTERACCIÓN CON AGENTE")
    print("="*50)
    
    client = AdvancedWebSocketClient(
        session_id="cd69a939-abdd-4add-9b42-26da3f83f2d9",
        user_id="48a4f563-4115-410c-957b-6070b1a1e7f3"
    )
    
    if await client.connect():
        # Enviar mensaje al agente
        await client.send_message("Necesito ayuda con mi pedido")
        await asyncio.sleep(2)
        
        # Simular respuesta de agente (esto se haría desde el backend)
        print("🤖 Simulando respuesta de agente...")
        
        # Escuchar por 15 segundos
        await client.receive_messages(15)
        
        await client.disconnect()

async def test_multiple_clients():
    """Prueba con múltiples clientes"""
    print("\n" + "="*50)
    print("👥 PRUEBA CON MÚLTIPLES CLIENTES")
    print("="*50)
    
    # Crear dos clientes para la misma sesión
    client1 = AdvancedWebSocketClient(
        session_id="cd69a939-abdd-4add-9b42-26da3f83f2d9",
        user_id="48a4f563-4115-410c-957b-6070b1a1e7f3"
    )
    
    client2 = AdvancedWebSocketClient(
        session_id="cd69a939-abdd-4add-9b42-26da3f83f2d9",
        user_id="test-user-2"
    )
    
    # Conectar ambos clientes
    if await client1.connect() and await client2.connect():
        print("✅ Ambos clientes conectados")
        
        # Cliente 1 envía mensaje
        await client1.send_message("Hola desde cliente 1")
        await asyncio.sleep(1)
        
        # Cliente 2 envía mensaje
        await client2.send_message("Hola desde cliente 2")
        await asyncio.sleep(1)
        
        # Escuchar mensajes en ambos clientes
        await asyncio.gather(
            client1.receive_messages(10),
            client2.receive_messages(10)
        )
        
        await client1.disconnect()
        await client2.disconnect()

async def main():
    """Función principal"""
    print("🚀 CLIENTE DE PRUEBA WEB SOCKET AVANZADO")
    print("="*50)
    
    try:
        # Ejecutar pruebas
        await test_basic_chat()
        await test_agent_interaction()
        await test_multiple_clients()
        
        print("\n✅ Todas las pruebas completadas")
        
    except KeyboardInterrupt:
        print("\n⏹️ Pruebas interrumpidas por el usuario")
    except Exception as e:
        print(f"\n❌ Error en las pruebas: {e}")

if __name__ == "__main__":
    asyncio.run(main()) 