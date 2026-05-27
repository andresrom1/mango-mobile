# Documentación de Proyecto: Mango App Móvil (Fase 1)

## 1. Visión General del Producto
Mango App es una aplicación móvil nativa/híbrida diseñada como herramienta de fidelización, retención y automatización para los clientes de Mango Broker de Seguros. Ante la restricción actual de APIs directas con las compañías aseguradoras, la app opera bajo un modelo de **utilidad offline, gestión de tickets asíncrona y gamificación disruptiva**.

---

## 2. Alcance Funcional y Características Detalladas

### 1. Billetera Digital (Documentación Local/Offline)
* **Descripción:** Repositorio local seguro para la portabilidad de documentos obligatorios del vehículo y conductor.
* **Características:**
    * **Carga manual/Admin:** Los archivos (Póliza en PDF, Tarjeta de Circulación, Licencia de Conducir) se asignan desde el panel de Laravel y se sincronizan al dispositivo.
    * **Modo Offline Estricto:** Almacenamiento local en el dispositivo para garantizar el acceso en rutas o zonas sin cobertura móvil (controles camineros).
    * **Formatos soportados:** PDF e imágenes optimizadas.

### 2. Botón SOS / Asistencia Mecánica
* **Descripción:** Acceso inmediato a servicios de asistencia ante emergencias.
* **Características:**
    * **Enrutamiento Dinámico:** Muestra los números telefónicos específicos de la grúa y asistencia de la compañía contratada por el usuario (Sancor, Río Uruguay, San Cristóbal, etc.).
    * **Llamada Directa:** Integración nativa con el discador del teléfono (`tel:`).
    * **Números de Emergencia:** Acceso rápido a Policía, Ambulancia y Bomberos locales según la geolocalización.

### 3. Reporte de Siniestros (Generador de Tickets)
* **Descripción:** Flujo estructurado paso a paso para documentar un accidente en el lugar del hecho.
* **Características:**
    * **Captura de Datos del Tercero:** Formulario guiado (Nombre, DNI, Aseguradora, Patente, Teléfono).
    * **Geolocalización:** Captura automática de coordenadas GPS del siniestro mediante la API nativa de ubicación (un solo uso, no en segundo plano).
    * **Módulo Multimedia (FilePond):** Carga de fotos del choque, cédula del tercero y carnet de conducir. Configurado con `revert: true` para cancelación limpia de archivos.
    * **Sincronización:** Genera un ticket estructurado directo en la base de datos SQL del panel de administración Laravel para su gestión manual ante la aseguradora.

### 4. Cotizador de Nuevos Riesgos (Upselling)
* **Descripción:** Canal ágil para la solicitud de nuevas pólizas (Hogar, Accidentes Personales, Tecnología, Bicicletas).
* **Características:**
    * **Formularios Simplificados:** Captura de datos esenciales reduciendo la fricción.
    * **Interfaz Conversacional o Tradicional:** Configurable para enviar la solicitud de cotización al panel de control como un lead caliente.

### 5. Sistema de Alertas y Notificaciones (Push / WhatsApp)
* **Descripción:** Canal de comunicación proactiva con el asegurado.
* **Características:**
    * **Notificaciones Push Nativa:** Recordatorios automáticos de vencimiento de cuotas, renovaciones y avisos de vigencia.
    * **Orquestación con Laravel + Laravel AI SDK + Whatsapp API:** Si el usuario no abre la notificación push en un tiempo determinado, el backend dispara un recordatorio alternativo vía WhatsApp.

### 6. Programa de Referidos
* **Descripción:** Motor de crecimiento orgánico y captación de leads a través de los clientes actuales.
* **Características:**
    * **Código/Enlace Único:** Cada usuario dispone de un link parametrizado (`mango.broker/ref/{id}`) generado por el backend de Laravel.
    * **Compartir en Un Clic:** Integración nativa con la API de compartir de WhatsApp.
    * **Trazabilidad:** Registro automático en la base de datos cuando un referido completa un formulario.

### 7. Centro de Ayuda Asistido por IA
* **Descripción:** Sección multimedia de autoasistencia interactiva.
* **Características:**
    * **Videos de Avatares de IA:** Reproducción optimizada de videos explicativos cortos (ej. Qué hacer en caso de robo de ruedas, cómo solicitar asistencia).
    * **Lenguaje Comercial:** Exclusión absoluta de terminología técnica de seguros. Se utiliza terminología clara para el cliente (ej. "Terceros Completo", "Todo Riesgo").
    * **FAQ Estática:** Preguntas frecuentes de resolución rápida.

### 8. Alertas Meteorológicas por Ubicación
* **Descripción:** Notificaciones preventivas ante eventos climáticos severos (ej. Granizo).
* **Características:**
    * **Geolocalización Pasiva:** Consulta basada únicamente en la última ubicación conocida guardada por el usuario o al abrir la app.
    * **Consumo de API del Clima:** Conexión del backend Laravel con servicios meteorológicos para enviar alertas Push geolocalizadas a los usuarios en las zonas afectadas.

### 9. Onboarding y UI ("Bienvenidos")
* **Descripción:** Flujo de inducción visual al instalar la aplicación por primera vez.
* **Características:**
    * **Animaciones Lottie:** Uso de archivos JSON ligeros para animaciones fluidas que no incrementen el tamaño de la app.
    * **Identidad de Marca:** Estética limpia, disruptiva y moderna que asocie a Mango con una solución tecnológica y no con burocracia tradicional.

### 10. Minijuego del Mango (Gamificación)
* **Descripción:** Estrategia de retención y engagement mediante torneos semanales/mensuales con premios reales.
* **Características:**
    * **Tecnología Web Ligera:** Desarrollado en HTML5/Canvas incrustado. Peso objetivo: inferior a 3 MB.
    * **Mecánica Casual:** Partidas cortas (<60 segundos), adictivas y de baja complejidad (ej. esquivar obstáculos).
    * **Seguridad del Score (Backend):** Validación estricta en Laravel de la sesión, tiempo de juego y encriptación de puntajes enviados para mitigar la inyección de datos falsos.

---

## 3. Consideraciones Técnicas Generales
* **Arquitectura de Datos:** El backend centralizado en Laravel manejará la autenticación, control de estados de tickets, resguardo de configuraciones locales de pólizas y validación del juego.
* **Despliegue Móvil:** Se recomienda empaquetar el frontend (Vue/Inertia) mediante **Capacitor** o compilar la app híbrida garantizando el acceso nativo al almacenamiento, cámara, GPS reactivo y notificaciones push sin la complejidad de un desarrollo 100% nativo por separado.
