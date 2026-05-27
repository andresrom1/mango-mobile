# API del Servicio Meteorológico Nacional Argentino
## Documentación basada en exploración empírica

**Versión:** 2.0
**Fecha de exploración inicial:** Mayo 2026
**Última actualización:** Mayo 2026
**Autor:** Equipo MANGO Insurance Broker
**Status:** Documentación interna — la API no es pública

---

## ⚠️ Cambios en v2.0 — Leer antes que nada

Esta documentación se mantiene íntegra desde v1.0 por valor histórico y de referencia. Los hallazgos posteriores **no invalidan lo anterior, lo extienden**. Los puntos críticos nuevos:

1. **El dominio `ws2.smn.gob.ar` aloja la página pública de alertas y es la fuente del JWT para integraciones que lo requieran** (sección "Hallazgo: gestión automatizada del JWT vía ws2").
2. **Existen feeds públicos en formato CAP/GeoRSS que NO requieren JWT ni IP allowlist** y son la fuente oficialmente expuesta por el SMN para consumo de terceros (sección "Hallazgo: feeds públicos CAP").
3. **La API privada (`ws1.smn.gob.ar`) rechaza con HTTP 403 "Host not in allowlist" peticiones desde IPs fuera del listado del SMN** — bloqueante operativo para backends fuera de Argentina (sección "Hallazgo: allowlist de IPs").
4. **Existen nuevos endpoints descubiertos en el código de `ha-ar-smn`**: `/warning/heat/area` y `/georef/location/coord` (sección "Hallazgo: endpoints adicionales").
5. **El catálogo real de niveles de alerta tiene 5 niveles, no 3.** El catálogo real de event IDs está completamente mapeado (sección "Hallazgo: catálogos completos").

**Para implementar el feature 4.4 de la app MANGO, ir directo a la sección "Hallazgo: feeds públicos CAP" — es la fuente de datos elegida.**

---

## Contexto

El SMN no publica documentación oficial de su API REST. Los endpoints documentados aquí fueron descubiertos mediante exploración programática del backend que alimenta el sitio oficial `smn.gob.ar`. Esta documentación cubre **solo los endpoints que respondieron HTTP 200** durante la exploración.

**Dos dominios productivos coexisten:**

| Dominio | Propósito | Autenticación |
|---------|-----------|---------------|
| `ws1.smn.gob.ar/v1/` | API REST versionada (moderna) | JWT en algunos endpoints |
| `ws.smn.gob.ar/map_items/` | Endpoints heredados que alimentan visualizadores de mapa | Sin autenticación |

---

## Tabla maestra de endpoints

| Endpoint | Método | JWT | Dominio | Status |
|----------|--------|-----|---------|--------|
| `/warning/alert/area` | GET | ✅ Requerido | ws1 | Activo |
| `/warning/alert/area/{area_id}` | GET | ✅ Requerido | ws1 | Activo |
| `/warning/alert/location/{location_id}` | GET | ❌ Opcional | ws1 | Activo |
| `/warning/shortterm/location/{location_id}` | GET | ❌ Opcional | ws1 | Activo |
| `/forecast/location/{location_id}` | GET | ❌ Opcional | ws1 | Activo |
| `/weather/location/{location_id}` | GET | ❌ Opcional | ws1 | Activo |
| `/georef/location` | GET | ✅ Requerido | ws1 | Activo |
| `/georef/location/{location_id}` | GET | ❌ Opcional | ws1 | Activo |
| `/sun/location/{location_id}` | GET | ✅ Requerido | ws1 | Activo |
| `/statistics/location/{location_id}` | GET | ✅ Requerido | ws1 | Activo |
| `/images/radar` | GET | ✅ Requerido | ws1 | Activo |
| `/images/satellite` | GET | ✅ Requerido | ws1 | Activo |
| `/map_items/forecast/{day}` | GET | ❌ No requiere | ws (viejo) | Activo |
| `/map_items/weather` | GET | ❌ No requiere | ws (viejo) | Activo |

**Nota crítica:** la asimetría en el requerimiento de JWT es importante para el diseño arquitectónico. Los endpoints que devuelven datos a granel (`/warning/alert/area`, `/georef/location`) requieren JWT. Los endpoints puntuales por location no.

---

## Autenticación

### Obtención del JWT

El JWT no se obtiene mediante un endpoint de login. La única forma documentada es:

1. Abrir `https://www.smn.gob.ar` en un navegador real
2. Inspeccionar las peticiones de red (DevTools → Network)
3. Copiar el header `authorization` de cualquier petición a `ws1.smn.gob.ar`

**Cloudflare protege smn.gob.ar.** Peticiones desde clientes HTTP estándar (curl, requests, etc.) reciben HTTP 403 con un challenge "Just a moment...". Solo navegadores reales pasan el challenge y obtienen el JWT.

### Características del token

```
Algoritmo:        HS256
Sub:              "web"
TTL:              1 hora exacta (3600 segundos)
Renovación:       No documentada — requiere nuevo browser visit
```

### Scopes del token

El JWT incluye 10 scopes activos:

```
ROLE_USER_FORECAST     ✅ Funcional (forecast/location)
ROLE_USER_GEOREF       ✅ Funcional (georef/*)
ROLE_USER_HISTORY      ⚠️  Activo en el token pero sin endpoints conocidos que respondan
ROLE_USER_IMAGES       ✅ Funcional (images/radar, images/satellite)
ROLE_USER_MAP          ⚠️  Activo en el token pero sin endpoints conocidos
ROLE_USER_MESSAGES     ⚠️  Activo en el token pero sin endpoints conocidos
ROLE_USER_RANKING      ⚠️  Activo en el token pero sin endpoints conocidos
ROLE_USER_STATISTICS   ✅ Funcional (statistics/location)
ROLE_USER_WARNING      ✅ Funcional (warning/alert/*, warning/shortterm/*)
ROLE_USER_WEATHER      ✅ Funcional (weather/location)
```

### Headers requeridos

Para cualquier endpoint que requiera JWT:

```http
authorization: JWT <token>
Accept: application/json
Origin: https://www.smn.gob.ar
Referer: https://www.smn.gob.ar/
User-Agent: Mozilla/5.0 ...
```

El `Referer` y `Origin` son obligatorios — sin ellos Cloudflare puede rechazar la petición incluso con JWT válido.

---

## Endpoints — Alertas y avisos

### `GET /warning/alert/area`

Devuelve **todas las áreas geográficas del país** con su pronóstico de alertas para hoy y los próximos 2 días.

**Autenticación:** JWT requerido

**Tamaño de respuesta:** ~520 KB (171 áreas)

**Respuesta:**

```json
[
  {
    "area_id": 762,
    "updated": "2026-05-24T17:03:18-03:00",
    "warnings": [
      {
        "date": "2026-05-25",
        "max_level": 1,
        "events": [
          {
            "id": 37,
            "max_level": 1,
            "levels": {
              "early_morning": 1,
              "morning": 1,
              "afternoon": 1,
              "night": 1
            }
          }
        ]
      }
    ],
    "reports": []
  }
]
```

**Campos:**

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `area_id` | int | Identificador único del área geográfica (rango observado: 283–3585) |
| `updated` | ISO 8601 | Última actualización del pronóstico (~cada 6 horas) |
| `warnings[]` | array | Pronóstico por día (típicamente 3 días: hoy + 2) |
| `warnings[].date` | YYYY-MM-DD | Fecha del pronóstico |
| `warnings[].max_level` | int | Nivel máximo agregado del día (ver escala abajo) |
| `warnings[].events[]` | array | Lista de fenómenos pronosticados para el día |
| `events[].id` | int | ID del fenómeno (catálogo no documentado oficialmente) |
| `events[].max_level` | int | Nivel máximo de este fenómeno en el día |
| `events[].levels` | object | Nivel desglosado por franja horaria |
| `reports[]` | array | Reservado — siempre vacío en las observaciones |

**Franjas horarias en `levels`:**

```
early_morning   madrugada (00:00–06:00)
morning         mañana (06:00–12:00)
afternoon       tarde (12:00–18:00)
night           noche (18:00–24:00)
```

**Valores observados:**
- `null` → sin pronóstico de alerta para esa franja
- `1` → nivel amarillo (presente en TODAS las áreas, todo el tiempo — no útil para alertar)
- `2` → nivel naranja (alerta significativa)
- `3` → nivel rojo (alerta severa)

---

### `GET /warning/alert/area/{area_id}`

Devuelve la información de un área específica. Misma estructura que el endpoint masivo.

**Autenticación:** JWT requerido

**Ejemplo:** `/warning/alert/area/841` (Santa Cruz, observado con nivel rojo activo).

---

### `GET /warning/alert/location/{location_id}`

Devuelve las alertas para una localidad específica.

**Autenticación:** ❌ **No requiere JWT** — el endpoint responde 200 sin authorization header.

**Comportamiento clave:** este endpoint internamente resuelve la localidad a su `area_id` y devuelve la información agregada. Múltiples localidades pueden compartir el mismo `area_id`.

**Respuesta:** idéntica a `/warning/alert/area/{area_id}`.

**Importancia arquitectónica:** dado que no requiere JWT, este es el endpoint preferido para integraciones que necesitan evitar la gestión de tokens.

---

### `GET /warning/shortterm/location/{location_id}`

Avisos a muy corto plazo (ACP) basados en imágenes de radar — pronóstico de fenómenos severos en las próximas ~3 horas.

**Autenticación:** ❌ No requiere JWT

**Respuesta observada:** `[]` (array vacío en todas las consultas durante la exploración — consistente con ausencia de actividad convectiva en otoño).

**Nota:** la estructura completa de respuesta solo puede observarse durante eventos convectivos activos.

---

## Endpoints — Pronóstico

### `GET /forecast/location/{location_id}`

Pronóstico extendido para una localidad (hasta 5 días).

**Autenticación:** ❌ No requiere JWT

**Respuesta:**

```json
{
  "updated": "2026-05-24T20:53:47-03:00",
  "location": {
    "id": 4864,
    "name": "Ciudad Autónoma de Buenos Aires",
    "department": "CABA",
    "province": "CABA",
    "type": "Ciudad",
    "coord": { "lon": -58.4258, "lat": -34.6217 }
  },
  "type": "location",
  "forecast": [
    {
      "date": "2026-05-25",
      "temp_min": 12.0,
      "temp_max": 17.0,
      "humidity_min": 79.0,
      "humidity_max": 90.0,
      "early_morning": { /* objeto franja */ },
      "morning":       { /* objeto franja */ },
      "afternoon":     { /* objeto franja */ },
      "night":         { /* objeto franja */ }
    }
  ]
}
```

**Estructura de cada franja horaria:**

```json
{
  "humidity": 90.0,
  "rain_prob_range": [0, 0],
  "gust_range": null,
  "temperature": 12.0,
  "visibility": "Buena",
  "rain06h": 0.0,
  "weather": {
    "description": "Mayormente nublado",
    "id": 37
  },
  "wind": {
    "direction": "NO",
    "deg": 337.5,
    "speed_range": [7, 12]
  },
  "river": null,
  "border": null
}
```

**Nota sobre IDs de `weather.id`:** este catálogo es **distinto** del catálogo de `events[].id` en `/warning/alert/*`. Ver sección "Catálogos de IDs" más abajo.

---

## Endpoints — Tiempo actual

### `GET /weather/location/{location_id}`

Condiciones meteorológicas actuales observadas en la estación más cercana.

**Autenticación:** ❌ No requiere JWT

**Respuesta:**

```json
{
  "date": "2026-05-25T00:00:00-03:00",
  "humidity": 91.0,
  "pressure": 1018.2,
  "feels_like": null,
  "temperature": 13.0,
  "visibility": 10.0,
  "weather": {
    "description": "Ligeramente nublado",
    "id": 13
  },
  "wind": {
    "direction": "Este",
    "deg": 90.0,
    "speed": 4.0
  },
  "station_id": 87585,
  "location": {
    "id": 4864,
    "name": "Ciudad Autónoma de Buenos Aires",
    "department": "CABA",
    "province": "CABA",
    "type": "Ciudad",
    "coord": { "lon": -58.4258, "lat": -34.6217 },
    "distance": 6.38
  }
}
```

**Campo importante:** `location.distance` indica la distancia en kilómetros entre la localidad consultada y la estación meteorológica real. Para algunas localidades rurales esta distancia puede ser de 50+ km, lo que afecta la precisión de los datos.

---

## Endpoints — Geografía

### `GET /georef/location`

Devuelve el catálogo **completo** de localidades del SMN.

**Autenticación:** ✅ JWT requerido

**Tamaño de respuesta:** ~10.622 localidades

**Respuesta:** array de objetos con la siguiente estructura:

```json
{
  "id": 4864,
  "name": "Ciudad Autónoma de Buenos Aires",
  "department": "CABA",
  "province": "CABA",
  "type": "Ciudad",
  "coord": { "lon": -58.4258, "lat": -34.6217 },
  "ref": {
    "station": {
      "id": 87585,
      "name": "BUENOS AIRES OBSERVATORIO",
      "distance": 6.38
    },
    "location_id": 2474,
    "area_id": 762
  }
}
```

**Tipos de localidad observados:**
- `Ciudad`
- `Localidad`
- `Municipio`
- `Paraje`

**Mapeo crítico:** este endpoint es la única fuente para resolver `location_id → area_id`. Necesario para enrolar clientes en el sistema de alertas.

---

### `GET /georef/location/{location_id}`

Información de una localidad específica.

**Autenticación:** ❌ No requiere JWT

**Respuesta:** un solo objeto con la misma estructura que los items de `/georef/location`.

---

## Endpoints — Datos astronómicos

### `GET /sun/location/{location_id}`

Datos de orto y ocaso solar para la fecha actual.

**Autenticación:** ✅ JWT requerido

**Respuesta:**

```json
{
  "location_id": 3059,
  "date": "2026-05-25",
  "sun": {
    "sunrise": "07:55",
    "sunset": "18:30"
  }
}
```

---

## Endpoints — Estadísticas climatológicas

### `GET /statistics/location/{location_id}`

Estadísticas climatológicas mensuales históricas (periodo 1991–2020).

**Autenticación:** ✅ JWT requerido

**Respuesta:**

```json
{
  "station_id": 87129,
  "list": [
    {
      "month": 1,
      "temp_max_abs": 44.5,
      "temp_min_abs": 11.8,
      "temp_max_mean": 34.2,
      "temp_min_mean": 20.7,
      "temp_mean": 27.0,
      "precip_max": 139.3,
      "period": "1991-2020"
    }
  ]
}
```

12 items en `list`, uno por mes del año. Datos en grados Celsius y precipitación en milímetros.

---

## Endpoints — Imágenes

### `GET /images/radar`

Lista de imágenes de radar Doppler disponibles, agrupadas por radar.

**Autenticación:** ✅ JWT requerido

**Respuesta:**

```json
[
  {
    "id": "RMA18_240",
    "product": "Colmax",
    "radar": "RMA18",
    "list": [
      "RMA18_240_ZH_CMAX_20260525_133159Z.png",
      "RMA18_240_ZH_CMAX_20260525_132346Z.png",
      "RMA18_240_ZH_CMAX_20260525_131535Z.png"
    ]
  }
]
```

**Estructura del nombre de archivo:**

```
RMA18_240_ZH_CMAX_20260525_133159Z.png
└─┬─┘ └┬┘ └┬┘ └─┬┘ └──┬───┘ └──┬──┘
  │    │   │   │     │        │
  │    │   │   │     │        └── timestamp UTC (HHMMSS)
  │    │   │   │     └── fecha UTC (YYYYMMDD)
  │    │   │   └── producto (CMAX = Composite Maximum)
  │    │   └── variable (ZH = reflectividad)
  │    └── alcance en km (240 km)
  └── identificador del radar
```

**Frecuencia de actualización observada:** ~cada 8 minutos.

**Productos observados:**
- `Colmax` (CMAX) — reflectividad máxima en la columna atmosférica, útil para detectar tormentas

**Construcción de URL para la imagen:** la documentación oficial del path completo no está disponible, pero el patrón sigue convenciones del SMN para servir imágenes estáticas.

---

### `GET /images/satellite`

Lista de imágenes satelitales disponibles, agrupadas por región y producto.

**Autenticación:** ✅ JWT requerido

**Respuesta:**

```json
[
  {
    "id": "VIS_C02_CEN_ALTA",
    "product": "Visible",
    "region": "Sectorizada Centro",
    "list": [
      "VIS_C02_CEN_ALTA_20260525_130021Z.jpg",
      "VIS_C02_CEN_ALTA_20260525_125021Z.jpg"
    ]
  }
]
```

**Frecuencia de actualización observada:** ~cada 10 minutos.

**Productos observados:**
- `Visible` — banda visible (C02)

---

## Endpoints legacy — `ws.smn.gob.ar/map_items/`

Estos endpoints viven en el dominio antiguo, alimentan los visualizadores de mapas del sitio del SMN, y **no requieren JWT**. Son menos estructurados que `/v1/` pero útiles como fallback.

### `GET ws.smn.gob.ar/map_items/forecast/{day}`

Pronóstico agregado de todas las estaciones del país para un día determinado.

**Autenticación:** Ninguna

**Parámetro `{day}`:**
- `0` → hoy (218 items)
- `1` → mañana (212 items)
- `2` → pasado mañana (212 items)
- `3` → +3 días (212 items)
- `4` → +4 días (189 items)
- `5+` → HTTP 503

**Respuesta:** array de objetos con la siguiente estructura:

```json
{
  "_id": "609d947e818e15902c74d831",
  "dist": 20.55,
  "lid": 9539,
  "fid": 9539,
  "name": "Tunuyan",
  "province": "Mendoza",
  "lat": "-33.58210373",
  "lon": "-69.02268982",
  "zoom": "2",
  "updated": 1557349200,
  "weather": {
    "day": 1,
    "morning_temp": 10,
    "morning_id": 2,
    "morning_desc": "Cielo parcialmente nublado. Vientos leves del sector sur.",
    "afternoon_temp": 22,
    "afternoon_id": 14,
    "afternoon_desc": "Nubosidad variable. Probabilidad de tormentas aisladas. Vientos leves del sector sur."
  }
}
```

**Atención:** el campo `updated` aparece con timestamps muy antiguos (2019) — es un valor estático heredado del esquema interno. Los datos meteorológicos en sí están actualizados.

---

### `GET ws.smn.gob.ar/map_items/weather`

Condiciones actuales y pronóstico combinados para todas las estaciones del país.

**Autenticación:** Ninguna

**Respuesta:** ~218 items con estructura similar a `map_items/forecast` pero con bloques adicionales de `weather` (actual) y `forecast` (extendido).

---

## Catálogos de IDs

### Niveles de alerta

Confirmados durante la exploración:

| Nivel | Significado | Frecuencia observada |
|-------|-------------|----------------------|
| `1` | Amarillo (sin riesgo significativo) | Presente en 100% de las áreas, todo el tiempo |
| `2` | Naranja (alerta significativa) | 52 áreas en mayo 2026 |
| `3` | Rojo (alerta severa) | 1 área (Santa Cruz) en mayo 2026 |

**Decisión de diseño recomendada:** usar `min_alert_level = 2` para evitar ruido (el nivel 1 cubre todo el país siempre).

### IDs de eventos en `/warning/*`

**Catálogo no disponible vía API.** Los IDs observados durante la exploración son:

```
[37, 39, 40, 41, 42, 45, 46, 47, 54]
```

Mapeo parcial inferido por contexto geográfico:

| event_id | Hipótesis | Evidencia |
|----------|-----------|-----------|
| `42` | Viento muy fuerte | Nivel rojo en Santa Cruz, franja madrugada, mayo |
| `40` | Helada o viento del sur | Nivel naranja en Pampa+Litoral, mayo |
| `37, 39, 41, 45, 46, 47, 54` | Desconocidos | Solo observados en nivel 1 |

**Estrategia recomendada:** alertar por `max_level` (severidad) en lugar de por `event.id` (tipo de fenómeno) — el nivel ya codifica la severidad y es suficiente para el caso de uso de seguros.

### IDs de tiempo en `/forecast` y `/weather`

Este es un catálogo **diferente** al anterior. Los IDs observados:

| ID | Descripción (versión corta) | Versión completa |
|----|----------------------------|------------------|
| `1` | Cielo algo nublado | — |
| `2` | Cielo parcialmente nublado | — |
| `3` | Nubosidad variable | — |
| `4` | Cielo nublado | Probabilidad de lluvias y tormentas, algunas fuertes |
| `10` | Nublado | — |
| `11` | Inestable con probables precipitaciones | — |
| `13` | Cielo parcialmente nublado o nublado | — |
| `14` | Nubosidad variable | Probabilidad de tormentas aisladas |
| `15` | Nubosidad variable | — |
| `17` | Cielo nublado | Probabilidad de lluvias y nevadas |
| `18` | Cielo parcialmente nublado a nublado | Probabilidad de neblinas |
| `25` | Parcialmente nublado | — |
| `37` | Mayormente nublado | — |
| `43` | Cubierto con humo | — |

Catálogo extraído de `map_items/forecast/1` mediante observación de los campos `morning_id` + `morning_desc` y `afternoon_id` + `afternoon_desc`.

### Direcciones de viento

Observadas en `weather` y `forecast`:

```
N, NE, E, SE, S, SO, O, NO        (formato corto, en forecast)
Norte, Noreste, Este, Sudeste,
Sur, Sudoeste, Oeste, Noroeste    (formato largo, en weather)
```

El campo `wind.deg` siempre acompaña con el valor numérico en grados.

---

## Modelo de relaciones

```
location_id (10.622 únicos)
    │
    │ /georef/location/{id}
    ▼
┌─────────────────────────┐
│ Localidad               │
│ - name, province        │
│ - coord (lat, lon)      │
│ - type (Ciudad, etc.)   │
└──────────┬──────────────┘
           │
           ├── ref.area_id (171 únicos)
           │       │
           │       │ /warning/alert/area/{id}
           │       ▼
           │   ┌─────────────────────┐
           │   │ Área meteorológica  │
           │   │ - warnings[]        │
           │   │ - events[]          │
           │   └─────────────────────┘
           │
           └── ref.station.id (~110 únicos)
                   │
                   │ (estaciones físicas observacionales)
                   ▼
               ┌─────────────────────┐
               │ Estación            │
               │ - name              │
               │ - distance (km)     │
               └─────────────────────┘
```

**Cardinalidades observadas:**
- 1 area_id ←→ muchas locations
- 1 station_id ←→ muchas locations
- 1 location ←→ 1 station (la más cercana)
- 1 location ←→ 1 area_id

---

## Cobertura geográfica conocida

`location_id` y `area_id` confirmados para ciudades principales:

| Ciudad | location_id | area_id | Estación cercana | Distancia |
|--------|-------------|---------|------------------|-----------|
| CABA | 4864 | 762 | BUENOS AIRES OBSERVATORIO | 6.38 km |
| Córdoba | 6425 | 805 | CORDOBA OBSERVATORIO | 2.59 km |
| Rosario | 2278 | 851 | ROSARIO AERO | 13.83 km |
| Mendoza | 9378 | 3352 | MENDOZA OBSERVATORIO | 3.40 km |
| Salta | 454 | 3359 | SALTA AERO | 5.66 km |
| Mar del Plata | 4317 | 774 | MAR DEL PLATA AERO | 4.61 km |
| La Plata | 4856 | 770 | LA PLATA AERO | 6.80 km |
| Santa Fe | 2195 | 852 | SAUCE VIEJO AERO | 11.98 km |
| Neuquén | 9903 | 829 | NEUQUEN AERO | 5.34 km |
| Villa Carlos Paz | 6781 | 816 | CORDOBA OBSERVATORIO | 29.40 km |
| San Miguel de Tucumán | 10118 | (pendiente) | — | — |
| San Carlos de Bariloche | 137 | (pendiente) | — | — |

---

## Endpoints verificados como inexistentes

Los siguientes endpoints fueron probados y respondieron HTTP 404 o 503. No están disponibles:

```
/warning/event          /warning/events
/warning/type           /warning/types
/warning/level          /warning/levels
/warning/phenomenon     /warning/phenomena
/warning/category       /warning
/warning/history        /warning/alert/history
/warning/area           /warning/event/{id}
/forecast/type          /weather/type
/map                    /map/list           /map/area
/map/area/polygon       /map/polygon        /map/areas
/map/warning            /map/forecast
/area                   /area/list          /area/{id}/polygon
/ranking                /ranking/list       /ranking/temperature
/ranking/precipitation  /ranking/wind       /ranking/station
/ranking/location       /statistics/ranking
/messages               /messages/list      /messages/types
/messages/area/{id}     /messages/location/{id}
/history/warning/*      /history/location/{id}
/images                 /radar              /satellite
/sun                    /georef             /georef/search
/georef/province
/map_items/warning      /map_items/alert
```

**Conclusión:** los scopes `ROLE_USER_HISTORY`, `ROLE_USER_MAP`, `ROLE_USER_MESSAGES`, `ROLE_USER_RANKING` están presentes en el JWT pero los endpoints asociados no fueron descubiertos. Pueden estar en paths no estándar o estar reservados para uso futuro del SMN.

---

## Confiabilidad y consideraciones operacionales

### Frecuencia de actualización observada

| Recurso | Cada |
|---------|------|
| `/warning/alert/*` (campo `updated`) | ~6 horas |
| `/images/radar` | ~8 minutos |
| `/images/satellite` | ~10 minutos |
| `/weather/location` | ~1 hora |
| `/forecast/location` | ~12 horas |

### Cloudflare y bot protection

El dominio `www.smn.gob.ar` está detrás de Cloudflare con bot protection activa. Esto **no afecta** a los subdominios `ws1.smn.gob.ar` ni `ws.smn.gob.ar` (los endpoints documentados aquí), pero sí impide scraping del sitio principal.

### Renovación del JWT

El JWT expira cada 1 hora exacta. Estrategias viables:

1. **Manual:** un operador renueva el token desde el browser una vez por día y lo carga en `.env`. Implica que algunos endpoints quedan ~23 horas/día sin acceso.
2. **Headless browser:** Playwright/Puppeteer abre `smn.gob.ar`, captura el JWT de los headers de red, lo expone vía endpoint interno. Es la solución de proyectos como OpenSMN y `ha-ar-smn`.
3. **Evitar el JWT:** usar exclusivamente los endpoints que no lo requieren (`/warning/alert/location/{id}`, `/forecast/location/{id}`, `/weather/location/{id}`, etc.). Posible para casos de uso que no necesitan acceso al dataset masivo (`/area` sin parámetro).

### datos.gob.ar — no viable como fallback

El portal `datos.gob.ar` tiene datasets del SMN, pero la última actualización registrada es de **2021-11-10**. Los datos están congelados hace más de 4 años. **No es viable como fuente operacional.**

---

## Referencias de proyectos open source que consumen esta API

| Proyecto | Lenguaje | Patrón |
|----------|----------|--------|
| OpenSMN | Node.js | Proxy con Playwright + caché |
| py-smn | Python | Cliente async con resolución estática/dinámica |
| ha-ar-smn | Python | Integración Home Assistant con polling diferenciado |

Estos proyectos pueden servir como referencia para resolver la renovación de JWT y patrones de consumo robusto.

---

## Changelog de esta documentación

| Fecha | Cambio |
|-------|--------|
| 2026-05-25 | Versión 1.0 — exploración empírica completa |
| 2026-05-26 | Versión 2.0 — hallazgos sobre feeds CAP públicos, allowlist de IPs, gestión automatizada del JWT vía ws2, endpoints adicionales (`/warning/heat/area`, `/georef/location/coord`), catálogo real de niveles (5) y event IDs completo |

---

# PARTE II — HALLAZGOS POSTERIORES (v2.0)

Esta sección documenta todo lo descubierto después de la exploración inicial. Está separada deliberadamente para preservar la documentación original sin modificarla. Donde hay contradicción, **prevalece lo de esta sección**.

---

## Hallazgo: allowlist de IPs

Durante la implementación se detectó que **los endpoints de `ws1.smn.gob.ar` y `ws.smn.gob.ar` rechazan con HTTP 403 "Host not in allowlist" cualquier petición desde IPs que no pertenezcan a un listado interno del SMN**. Esto se verificó:

- Desde servidores cloud genéricos (Google Cloud, AWS us-east, Anthropic compute) → 403
- Desde browsers reales con IP de ISP argentino → 200

**El error literal del servidor es `"Host not in allowlist"`.** El mensaje es confuso porque sugiere un problema de header `Host`, pero en realidad es filtrado de IP origen a nivel de aplicación (no Cloudflare, no CORS).

### Impacto operativo

| Dónde corre el backend | API privada (`ws1`, `ws`) | Feeds CAP públicos (`ssl.smn.gob.ar`) |
|---|---|---|
| Servidor argentino (Donweb, etc.) | ✅ Funciona | ✅ Funciona |
| Cloud fuera de Argentina | ❌ 403 | ✅ Funciona |

### Conclusión arquitectónica

**La API privada de `ws1.smn.gob.ar` no es una opción viable si el backend está hosteado fuera de Argentina.** Para uso desde infraestructura cloud genérica, **la única ruta confiable son los feeds CAP públicos** (siguiente sección).

---

## Hallazgo: feeds públicos CAP — la fuente de datos elegida

El SMN expone los avisos meteorológicos en **CAP (Common Alerting Protocol)**, el estándar ISO/OASIS internacional para alertas de emergencia. Estos feeds:

- **No requieren JWT.**
- **No tienen restricción de IP** (están en `ssl.smn.gob.ar`, separado de `ws1`).
- **Tienen licencia CC BY 4.0 — uso comercial permitido con atribución.**
- **Son los oficialmente expuestos por el SMN para consumo de terceros.**

### URL principal — Avisos a Corto Plazo (ACP)

```
https://ssl.smn.gob.ar/feeds/avisocorto_GeoRSS.xml
```

Devuelve un feed RSS con todos los Avisos a Corto Plazo vigentes en Argentina. Cuando no hay ACP activos, devuelve un único `<item>` con el texto:

```
"No se han emitido Avisos Meteorológicos a corto plazo en la REPUBLICA ARGENTINA"
```

Cuando hay ACP activos, cada `<item>` tiene un campo `<link>` que apunta al XML CAP individual con los detalles completos del aviso.

### URL hub de canales

```
https://ssl.smn.gob.ar/CAP/AR.php
```

Lista todos los canales CAP disponibles. Hay tres canales principales:

| Canal | URL feed |
|---|---|
| Alertas y Advertencias | `https://ssl.smn.gob.ar/CAP/AR.php` |
| Aviso a Corto Plazo | `https://ssl.smn.gob.ar/feeds/avisocorto_GeoRSS.xml` |
| Aviso a Corto Plazo (CAP RSS) | `https://ssl.smn.gob.ar/feeds/CAP/avisocortoplazo/rss_acpCAP.xml` |

### Estructura de un XML CAP de un ACP individual

Ejemplo real (un aviso por tormenta naranja del 2026-02-03):

```xml
<?xml version="1.0" encoding="UTF-8"?>
<cap:alert xmlns:cap="urn:oasis:names:tc:emergency:cap:1.2">
  <cap:identifier>urn:oid:2.49.0.1.32.0.2026.02.03.17.43.00</cap:identifier>
  <cap:sender>smn@smn.gov.ar</cap:sender>
  <cap:sent>2026-02-03T17:43:00-03:00</cap:sent>
  <cap:status>Actual</cap:status>
  <cap:msgType>Alert</cap:msgType>
  <cap:scope>Public</cap:scope>
  <cap:info>
    <cap:category>Met</cap:category>
    <cap:event>TORMENTAS FUERTES CON LLUVIAS INTENSAS Y OCASIONAL CAIDA DE GRANIZO - AVISO NARANJA</cap:event>
    <cap:urgency>Immediate</cap:urgency>
    <cap:severity>Severe</cap:severity>
    <cap:certainty>Observed</cap:certainty>
    <cap:expires>2026-02-03T18:43:00-03:00</cap:expires>
    <cap:senderName>SERVICIO METEOROLOGICO NACIONAL - ARGENTINA</cap:senderName>
    <cap:headline>AVISO NARANJA POR TORMENTAS FUERTES CON LLUVIAS INTENSAS Y OCASIONAL CAIDA DE GRANIZO</cap:headline>
    <cap:description> --- </cap:description>
    <cap:instruction> --- </cap:instruction>
    <cap:web>https://ssl.smn.gob.ar/feeds/CAP/avisocortoplazo/2026_02_03_1743_cap_es.xml</cap:web>
    <cap:area>
      <cap:areaDesc>BUENOS AIRES: JOSE C. PAZ - LUJAN - MORENO - PILAR.</cap:areaDesc>
      <cap:polygon>-34.64,-59.17 -34.53,-59.30 -34.45,-59.02 -34.40,-58.87 -34.54,-58.72 -34.58,-58.89 -34.56,-59.01 -34.64,-59.17</cap:polygon>
    </cap:area>
  </cap:info>
</cap:alert>
```

### Campos CAP relevantes para MANGO

| Campo | Tipo | Uso en MANGO |
|---|---|---|
| `cap:identifier` | string | ID único del aviso. Clave de dedupe (no procesar dos veces el mismo). |
| `cap:sent` | ISO 8601 | Cuándo lo emitió el SMN. |
| `cap:status` | enum | "Actual" (real). Ignorar "Test", "Exercise", "Draft". |
| `cap:msgType` | enum | "Alert" (nuevo), "Update" (actualización), "Cancel" (cancelación). Procesar los tres. |
| `cap:event` | string | Título del evento — texto a mostrar al cliente. |
| `cap:severity` | enum | "Minor", "Moderate", "Severe", "Extreme". Filtrar a "Severe" o más. |
| `cap:certainty` | enum | "Observed", "Likely", "Possible", "Unlikely". |
| `cap:expires` | ISO 8601 | Hasta cuándo aplica. **Crítico** — descartar avisos vencidos. |
| `cap:areaDesc` | string | Descripción textual del área afectada. |
| `cap:polygon` | string | Lista de coordenadas `lat,lon` separadas por espacios. Cierra en el mismo punto del inicio (polígono cerrado). **Este es el dato clave para el point-in-polygon en el cliente.** |

### URL canónica del aviso individual

El formato observado para cada aviso es:

```
https://ssl.smn.gob.ar/feeds/CAP/avisocortoplazo/{YYYY}_{MM}_{DD}_{HHMM}_cap_es.xml
```

Ejemplo: `https://ssl.smn.gob.ar/feeds/CAP/avisocortoplazo/2026_02_03_1743_cap_es.xml`

### Frecuencia de publicación

Los ACP son episódicos — solo existen durante actividad convectiva. Pueden pasar semanas sin avisos en otoño/invierno, o publicarse varios por día en temporada de tormentas (octubre-marzo).

### Atribución obligatoria (licencia CC BY 4.0)

La app MANGO debe incluir, donde se muestre la alerta o en el módulo "Acerca de":

```
Datos meteorológicos: Servicio Meteorológico Nacional - Licencia CC BY 4.0
```

---

## Hallazgo: gestión automatizada del JWT vía ws2

Si en algún momento se necesita usar la API privada de `ws1.smn.gob.ar` (por ejemplo, desde un servidor argentino que sí pasa la allowlist), el proyecto open source `ha-ar-smn` reveló el patrón oficial de obtención del JWT.

### El dominio fuente del token

```
https://ws2.smn.gob.ar/
```

Es donde vive la página pública de alertas (`https://ws2.smn.gob.ar/alertas`) y de donde la propia web del SMN obtiene su JWT. **No tiene Cloudflare** (a diferencia de `www.smn.gob.ar` que sí lo tiene).

### Constante en el código fuente de ha-ar-smn

```python
TOKEN_URL: Final = "https://ws2.smn.gob.ar/"
```

### Patrón de obtención

1. GET `https://ws2.smn.gob.ar/` con User-Agent de browser real.
2. El HTML devuelto incluye un bloque de JavaScript que setea el token en `localStorage`.
3. Buscar con regex el patrón `localStorage.setItem('token', 'eyJ...')`.
4. Extraer el JWT.
5. Decodificar el payload base64url y leer `exp`.
6. Cachear el token en memoria/Redis hasta 5 minutos antes de `exp` (TTL real ~55 min).
7. Al expirar, repetir desde 1.

### Características del token

| Atributo | Valor |
|---|---|
| Algoritmo | HS256 |
| Sub | "web" |
| TTL | 3600 segundos (1 hora exacta) |
| Renovación | No hay endpoint — re-scrapear ws2 |
| Cloudflare | No protege ws2 |

### Importante

**Este patrón no debe usarse desde fuera de Argentina**, porque aunque obtengas el JWT, los endpoints de `ws1` van a rechazar las peticiones por la allowlist de IPs (ver hallazgo anterior).

---

## Hallazgo: endpoints adicionales descubiertos en ha-ar-smn

El código fuente de `ha-ar-smn` reveló endpoints no documentados en v1.0 que sí existen en `ws1`:

### `GET /warning/heat/area/{area_id}`

Alertas de calor extremo. Estructura análoga a `/warning/alert/area/{area_id}` pero específica para olas de calor (no incluye otros eventos). Requiere JWT.

### `GET /georef/location/coord?lat={lat}&lon={lon}`

Resuelve coordenadas GPS a una localidad del catálogo del SMN. Devuelve el `location_id` más cercano a las coordenadas dadas. Sin necesidad de bajar el dataset completo de `/georef/location`. Requiere JWT.

**Uso típico:** dado un GPS de cliente, obtener su `location_id` para luego consultar alertas o pronóstico de esa localidad.

---

## Hallazgo: catálogos completos (corrección a v1.0)

### Niveles de alerta — son 5, no 3

La v1.0 documentó 3 niveles (amarillo / naranja / rojo). El catálogo real visible en la página oficial de alertas y en el código de ha-ar-smn tiene **5 niveles**:

| Nivel | Nombre oficial | Color | Significado |
|---|---|---|---|
| 1 | Sin alerta | Blanco / transparente | No hay aviso para esta área en este momento |
| 2 | Advertencia | Violeta | Aviso preventivo, baja severidad |
| 3 | Alerta amarilla | Amarillo | Fenómenos con capacidad de daño |
| 4 | Alerta naranja | Naranja | Fenómenos meteorológicos peligrosos |
| 5 | Alerta roja | Rojo | Fenómenos excepcionales — emergencia |

**Decisión recomendada para MANGO:** umbral `>= 3` (amarilla en adelante) para alertas que requieran acción del cliente.

### Catálogo completo de event IDs

La v1.0 tenía mapeo parcial inferido. El catálogo completo confirmado en el código de ha-ar-smn es:

| event_id | Fenómeno |
|---|---|
| 37 | Lluvia |
| 39 | Viento |
| 40 | Niebla |
| 41 | Tormenta |
| 42 | Nevada |
| 43 | Altas temperaturas |
| 44 | Bajas temperaturas |
| 45 | Ceniza volcánica |
| 46 | Polvo en suspensión |
| 47 | Viento zonda |
| 54 | Humo |

**Para MANGO**, los eventos con potencial de daño asegurable son principalmente:
- 41 (Tormenta) — granizo, daños al vehículo
- 42 (Nevada) — daños por nieve
- 39 (Viento) y 47 (Viento zonda) — caída de objetos sobre el vehículo

---

## Decisión final de arquitectura para MANGO

Después de la exploración completa, el feature 4.4 (Alertas Meteorológicas) **NO usará la API privada de ws1**. Usará exclusivamente:

```
https://ssl.smn.gob.ar/feeds/avisocorto_GeoRSS.xml
```

Razones consolidadas:

1. **Sin JWT** — cero gestión de credenciales.
2. **Sin allowlist de IP** — funciona desde cualquier infraestructura.
3. **Estándar internacional CAP** — librerías de parsing maduras.
4. **Polígonos geográficos incluidos** — permite point-in-polygon en el cliente con GPS exacto.
5. **Curado por meteorólogo del SMN** — cero falsos positivos.
6. **Licencia CC BY 4.0** — uso comercial permitido con atribución.
7. **Es el endpoint que el SMN ofrece oficialmente** — no scrapeamos nada interno.

Los detalles de implementación están en `mango-app-specs.md` sección 4.4.

---

*Esta documentación es interna de MANGO Insurance Broker. La API del SMN no es pública y puede cambiar sin previo aviso. Validar antes de cada release.*
