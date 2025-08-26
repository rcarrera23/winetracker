import uuid
from datetime import datetime, date, timedelta
from typing import Optional, List, Dict, Any
from app.core.database import get_db_connection
from app.models.shipping import (
    ShippingZone, ShippingZoneCreate, ShippingZoneUpdate, ShippingZoneResponse,
    ShippingRate, ShippingRateCreate, ShippingRateUpdate, ShippingRateResponse,
    ShippingAddress, ShippingAddressCreate, ShippingAddressUpdate, ShippingAddressResponse,
    Shipment, ShipmentCreate, ShipmentUpdate, ShipmentResponse,
    ShippingCalculation, ShippingCalculationRequest, ShippingMethod, ShippingStatus,
    TrackingEvent
)

class ShippingService:
    """Servicio para gestión de envíos"""

    @staticmethod
    def create_shipping_zone(zone_data: ShippingZoneCreate) -> Dict[str, Any]:
        """Crear zona de envío"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a la base de datos"}
            
            cursor = conn.cursor()
            zone_id = str(uuid.uuid4())
            
            cursor.execute("""
                INSERT INTO shipping_zones (
                    id, name, description, countries, states, cities, 
                    postal_codes, is_active, created_at, updated_at
                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, (
                zone_id, zone_data.name, zone_data.description,
                zone_data.countries, zone_data.states, zone_data.cities,
                zone_data.postal_codes, zone_data.is_active,
                datetime.utcnow(), datetime.utcnow()
            ))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            return {"success": True, "zone_id": zone_id}
            
        except Exception as e:
            print(f"❌ Error creando zona de envío: {e}")
            return {"success": False, "error": str(e)}

    @staticmethod
    def get_shipping_zones() -> List[ShippingZoneResponse]:
        """Obtener todas las zonas de envío"""
        try:
            conn = get_db_connection()
            if not conn:
                return []
            
            cursor = conn.cursor()
            cursor.execute("""
                SELECT id, name, description, countries, states, cities,
                       postal_codes, is_active, created_at, updated_at
                FROM shipping_zones
                WHERE is_active = TRUE
                ORDER BY name
            """)
            
            zones = []
            for row in cursor.fetchall():
                zones.append(ShippingZoneResponse(
                    id=row[0],
                    name=row[1],
                    description=row[2],
                    countries=row[3] or [],
                    states=row[4] or [],
                    cities=row[5] or [],
                    postal_codes=row[6] or [],
                    is_active=row[7],
                    created_at=row[8],
                    updated_at=row[9]
                ))
            
            cursor.close()
            conn.close()
            
            return zones
            
        except Exception as e:
            print(f"❌ Error obteniendo zonas de envío: {e}")
            return []

    @staticmethod
    def create_shipping_rate(rate_data: ShippingRateCreate) -> Dict[str, Any]:
        """Crear tarifa de envío"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a la base de datos"}
            
            cursor = conn.cursor()
            rate_id = str(uuid.uuid4())
            
            cursor.execute("""
                INSERT INTO shipping_rates (
                    id, zone_id, method, min_weight, max_weight, base_rate,
                    per_kg_rate, min_delivery_days, max_delivery_days,
                    is_active, created_at, updated_at
                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, (
                rate_id, rate_data.zone_id, rate_data.method.value,
                rate_data.min_weight, rate_data.max_weight, rate_data.base_rate,
                rate_data.per_kg_rate, rate_data.min_delivery_days,
                rate_data.max_delivery_days, rate_data.is_active,
                datetime.utcnow(), datetime.utcnow()
            ))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            return {"success": True, "rate_id": rate_id}
            
        except Exception as e:
            print(f"❌ Error creando tarifa de envío: {e}")
            return {"success": False, "error": str(e)}

    @staticmethod
    def get_shipping_rates(zone_id: Optional[str] = None) -> List[ShippingRateResponse]:
        """Obtener tarifas de envío"""
        try:
            conn = get_db_connection()
            if not conn:
                return []
            
            cursor = conn.cursor()
            
            query = """
                SELECT sr.id, sr.zone_id, sz.name as zone_name, sr.method,
                       sr.min_weight, sr.max_weight, sr.base_rate, sr.per_kg_rate,
                       sr.min_delivery_days, sr.max_delivery_days, sr.is_active,
                       sr.created_at, sr.updated_at
                FROM shipping_rates sr
                JOIN shipping_zones sz ON sr.zone_id = sz.id
                WHERE sr.is_active = TRUE
            """
            params = []
            
            if zone_id:
                query += " AND sr.zone_id = %s"
                params.append(zone_id)
            
            query += " ORDER BY sz.name, sr.method"
            
            cursor.execute(query, params)
            
            rates = []
            for row in cursor.fetchall():
                rates.append(ShippingRateResponse(
                    id=row[0],
                    zone_id=row[1],
                    zone_name=row[2],
                    method=ShippingMethod(row[3]),
                    min_weight=row[4],
                    max_weight=row[5],
                    base_rate=row[6],
                    per_kg_rate=row[7],
                    min_delivery_days=row[8],
                    max_delivery_days=row[9],
                    is_active=row[10],
                    created_at=row[11],
                    updated_at=row[12]
                ))
            
            cursor.close()
            conn.close()
            
            return rates
            
        except Exception as e:
            print(f"❌ Error obteniendo tarifas de envío: {e}")
            return []

    @staticmethod
    def calculate_shipping_cost(
        origin_address: Dict[str, Any],
        destination_address: Dict[str, Any],
        weight: float,
        insurance_value: Optional[float] = None
    ) -> List[ShippingCalculation]:
        """Calcular costos de envío"""
        try:
            conn = get_db_connection()
            if not conn:
                return []
            
            cursor = conn.cursor()
            
            # Determinar zona de destino
            destination_country = destination_address.get("country", "")
            destination_state = destination_address.get("state", "")
            destination_city = destination_address.get("city", "")
            destination_postal = destination_address.get("postal_code", "")
            
            print(f"🔍 Buscando zona para: {destination_country}, {destination_state}, {destination_city}, {destination_postal}")
            
            # Buscar zona que coincida - simplificar la lógica
            cursor.execute("""
                SELECT id, name FROM shipping_zones
                WHERE is_active = TRUE AND (
                    %s = ANY(countries) OR
                    %s = ANY(states) OR
                    %s = ANY(cities) OR
                    %s = ANY(postal_codes)
                )
                LIMIT 1
            """, [destination_country, destination_state, destination_city, destination_postal])
            
            zone_result = cursor.fetchone()
            print(f"🔍 Resultado de búsqueda: {zone_result}")
            
            if not zone_result:
                # Usar zona por defecto (nacional)
                cursor.execute("""
                    SELECT id, name FROM shipping_zones
                    WHERE name = 'Nacional' AND is_active = TRUE
                    LIMIT 1
                """)
                zone_result = cursor.fetchone()
                print(f"🔍 Zona por defecto: {zone_result}")
            
            if not zone_result:
                print("❌ No se encontró ninguna zona")
                return []
            
            zone_id, zone_name = zone_result
            print(f"✅ Zona encontrada: {zone_name} ({zone_id})")
            
            # Obtener tarifas para la zona
            cursor.execute("""
                SELECT method, min_weight, max_weight, base_rate, per_kg_rate,
                       min_delivery_days, max_delivery_days
                FROM shipping_rates
                WHERE zone_id = %s AND is_active = TRUE
                AND %s BETWEEN min_weight AND max_weight
            """, [zone_id, weight])
            
            rates = cursor.fetchall()
            print(f"🔍 Tarifas encontradas: {len(rates)}")
            
            calculations = []
            for row in rates:
                method = ShippingMethod(row[0])
                min_weight = float(row[1])
                max_weight = float(row[2])
                base_rate = float(row[3])
                per_kg_rate = float(row[4])
                min_days = int(row[5])
                max_days = int(row[6])
                
                # Calcular costo
                weight_rate = weight * per_kg_rate
                total_cost = base_rate + weight_rate
                
                # Agregar seguro si se especifica
                insurance_rate = 0
                if insurance_value:
                    insurance_rate = insurance_value * 0.01  # 1% del valor
                    total_cost += insurance_rate
                
                print(f"💰 Cálculo: {method.value} - Base: {base_rate}, Peso: {weight_rate}, Total: {total_cost}")
                
                calculations.append(ShippingCalculation(
                    zone_id=zone_id,
                    method=method,
                    weight=weight,
                    base_rate=base_rate,
                    weight_rate=weight_rate,
                    insurance_rate=insurance_rate,
                    total_cost=total_cost,
                    estimated_days=(min_days + max_days) // 2,
                    available_methods=[ShippingMethod.STANDARD, ShippingMethod.EXPRESS]
                ))
            
            cursor.close()
            conn.close()
            
            return calculations
            
        except Exception as e:
            print(f"❌ Error calculando costo de envío: {e}")
            return []

    @staticmethod
    def create_shipping_address(user_id: str, address_data: ShippingAddressCreate) -> Dict[str, Any]:
        """Crear dirección de envío"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a la base de datos"}
            
            cursor = conn.cursor()
            address_id = str(uuid.uuid4())
            
            # Si es la dirección por defecto, desactivar otras
            if address_data.is_default:
                cursor.execute("""
                    UPDATE shipping_addresses 
                    SET is_default = FALSE 
                    WHERE user_id = %s
                """, [user_id])
            
            cursor.execute("""
                INSERT INTO shipping_addresses (
                    id, user_id, first_name, last_name, company, address_line1,
                    address_line2, city, state, postal_code, country, phone,
                    is_default, created_at, updated_at
                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, (
                address_id, user_id, address_data.first_name, address_data.last_name,
                address_data.company, address_data.address_line1, address_data.address_line2,
                address_data.city, address_data.state, address_data.postal_code,
                address_data.country, address_data.phone, address_data.is_default,
                datetime.utcnow(), datetime.utcnow()
            ))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            return {"success": True, "address_id": address_id}
            
        except Exception as e:
            print(f"❌ Error creando dirección de envío: {e}")
            return {"success": False, "error": str(e)}

    @staticmethod
    def get_user_shipping_addresses(user_id: str) -> List[ShippingAddressResponse]:
        """Obtener direcciones de envío del usuario"""
        try:
            conn = get_db_connection()
            if not conn:
                return []
            
            cursor = conn.cursor()
            cursor.execute("""
                SELECT id, user_id, first_name, last_name, company, address_line1,
                       address_line2, city, state, postal_code, country, phone,
                       is_default, created_at, updated_at
                FROM shipping_addresses
                WHERE user_id = %s
                ORDER BY is_default DESC, created_at DESC
            """, [user_id])
            
            addresses = []
            for row in cursor.fetchall():
                addresses.append(ShippingAddressResponse(
                    id=row[0],
                    user_id=row[1],
                    first_name=row[2],
                    last_name=row[3],
                    company=row[4],
                    address_line1=row[5],
                    address_line2=row[6],
                    city=row[7],
                    state=row[8],
                    postal_code=row[9],
                    country=row[10],
                    phone=row[11],
                    is_default=row[12],
                    created_at=row[13],
                    updated_at=row[14]
                ))
            
            cursor.close()
            conn.close()
            
            return addresses
            
        except Exception as e:
            print(f"❌ Error obteniendo direcciones de envío: {e}")
            return []

    @staticmethod
    def create_shipment(shipment_data: ShipmentCreate) -> Dict[str, Any]:
        """Crear envío"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a la base de datos"}
            
            cursor = conn.cursor()
            shipment_id = str(uuid.uuid4())
            tracking_number = f"WT{datetime.utcnow().strftime('%Y%m%d%H%M%S')}{shipment_id[:8].upper()}"
            
            # Calcular costo de envío
            calculations = ShippingService.calculate_shipping_cost(
                shipment_data.origin_address,
                shipment_data.destination_address,
                shipment_data.weight
            )
            
            if not calculations:
                return {"success": False, "error": "No se pudo calcular el costo de envío"}
            
            # Usar el primer cálculo disponible
            calculation = calculations[0]
            shipping_cost = calculation.total_cost
            total_cost = shipping_cost + shipment_data.insurance_cost
            
            # Calcular fecha estimada de entrega
            estimated_delivery = date.today() + timedelta(days=calculation.estimated_days)
            
            cursor.execute("""
                INSERT INTO shipments (
                    id, order_id, tracking_number, carrier, method, status,
                    origin_address, destination_address, weight, dimensions,
                    shipping_cost, insurance_cost, total_cost, estimated_delivery,
                    tracking_events, notes, created_at, updated_at
                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, (
                shipment_id, shipment_data.order_id, tracking_number,
                shipment_data.carrier, shipment_data.method.value,
                ShippingStatus.PENDING.value, shipment_data.origin_address,
                shipment_data.destination_address, shipment_data.weight,
                shipment_data.dimensions, shipping_cost, shipment_data.insurance_cost,
                total_cost, estimated_delivery, [], shipment_data.notes,
                datetime.utcnow(), datetime.utcnow()
            ))
            
            conn.commit()
            cursor.close()
            conn.close()
            
            return {
                "success": True,
                "shipment_id": shipment_id,
                "tracking_number": tracking_number,
                "shipping_cost": shipping_cost,
                "total_cost": total_cost,
                "estimated_delivery": estimated_delivery.isoformat()
            }
            
        except Exception as e:
            print(f"❌ Error creando envío: {e}")
            return {"success": False, "error": str(e)}

    @staticmethod
    def get_shipment_by_tracking(tracking_number: str) -> Optional[ShipmentResponse]:
        """Obtener envío por número de tracking"""
        try:
            conn = get_db_connection()
            if not conn:
                return None
            
            cursor = conn.cursor()
            cursor.execute("""
                SELECT s.id, s.order_id, o.order_number, s.tracking_number,
                       s.carrier, s.method, s.status, s.origin_address,
                       s.destination_address, s.weight, s.dimensions,
                       s.shipping_cost, s.insurance_cost, s.total_cost,
                       s.estimated_delivery, s.actual_delivery, s.tracking_events,
                       s.notes, s.created_at, s.updated_at
                FROM shipments s
                JOIN orders o ON s.order_id = o.id
                WHERE s.tracking_number = %s
            """, [tracking_number])
            
            row = cursor.fetchone()
            if not row:
                cursor.close()
                conn.close()
                return None
            
            shipment = ShipmentResponse(
                id=row[0],
                order_id=row[1],
                order_number=row[2],
                tracking_number=row[3],
                carrier=row[4],
                method=ShippingMethod(row[5]),
                status=ShippingStatus(row[6]),
                origin_address=row[7],
                destination_address=row[8],
                weight=row[9],
                dimensions=row[10],
                shipping_cost=row[11],
                insurance_cost=row[12],
                total_cost=row[13],
                estimated_delivery=row[14],
                actual_delivery=row[15],
                tracking_events=row[16] or [],
                notes=row[17],
                created_at=row[18],
                updated_at=row[19]
            )
            
            cursor.close()
            conn.close()
            
            return shipment
            
        except Exception as e:
            print(f"❌ Error obteniendo envío: {e}")
            return None

    @staticmethod
    def update_shipment_status(
        shipment_id: str,
        status: ShippingStatus,
        tracking_events: Optional[List[Dict[str, Any]]] = None
    ) -> Dict[str, Any]:
        """Actualizar estado del envío"""
        try:
            conn = get_db_connection()
            if not conn:
                return {"success": False, "error": "Error de conexión a la base de datos"}
            
            cursor = conn.cursor()
            
            # Si el estado es DELIVERED, establecer fecha de entrega
            actual_delivery = None
            if status == ShippingStatus.DELIVERED:
                actual_delivery = date.today()
            
            cursor.execute("""
                UPDATE shipments
                SET status = %s, actual_delivery = %s, tracking_events = %s, updated_at = %s
                WHERE id = %s
            """, [status.value, actual_delivery, tracking_events or [], datetime.utcnow(), shipment_id])
            
            if cursor.rowcount == 0:
                cursor.close()
                conn.close()
                return {"success": False, "error": "Envío no encontrado"}
            
            conn.commit()
            cursor.close()
            conn.close()
            
            return {"success": True, "message": f"Estado actualizado a {status.value}"}
            
        except Exception as e:
            print(f"❌ Error actualizando estado del envío: {e}")
            return {"success": False, "error": str(e)}

    @staticmethod
    def get_order_shipments(order_id: str) -> List[ShipmentResponse]:
        """Obtener envíos de un pedido"""
        try:
            conn = get_db_connection()
            if not conn:
                return []
            
            cursor = conn.cursor()
            cursor.execute("""
                SELECT s.id, s.order_id, o.order_number, s.tracking_number,
                       s.carrier, s.method, s.status, s.origin_address,
                       s.destination_address, s.weight, s.dimensions,
                       s.shipping_cost, s.insurance_cost, s.total_cost,
                       s.estimated_delivery, s.actual_delivery, s.tracking_events,
                       s.notes, s.created_at, s.updated_at
                FROM shipments s
                JOIN orders o ON s.order_id = o.id
                WHERE s.order_id = %s
                ORDER BY s.created_at DESC
            """, [order_id])
            
            shipments = []
            for row in cursor.fetchall():
                shipments.append(ShipmentResponse(
                    id=row[0],
                    order_id=row[1],
                    order_number=row[2],
                    tracking_number=row[3],
                    carrier=row[4],
                    method=ShippingMethod(row[5]),
                    status=ShippingStatus(row[6]),
                    origin_address=row[7],
                    destination_address=row[8],
                    weight=row[9],
                    dimensions=row[10],
                    shipping_cost=row[11],
                    insurance_cost=row[12],
                    total_cost=row[13],
                    estimated_delivery=row[14],
                    actual_delivery=row[15],
                    tracking_events=row[16] or [],
                    notes=row[17],
                    created_at=row[18],
                    updated_at=row[19]
                ))
            
            cursor.close()
            conn.close()
            
            return shipments
            
        except Exception as e:
            print(f"❌ Error obteniendo envíos del pedido: {e}")
            return [] 