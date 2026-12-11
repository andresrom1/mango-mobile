# Traspaso a backend · Mango Mobile `1.0.0+4006`

**7 de diciembre de 2026** · Android · `ar.com.mangobroker.mango_mobile`

El cliente `4006` incorpora dos cambios que requieren coordinación. Los avisos de documentos pasan a entregarse por instalación mediante Firebase Cloud Messaging (FCM). La baja de cuenta espera una confirmación `204` antes de cerrar la sesión y limpiar el dispositivo. SOS y las alertas del SMN conservan sus contratos actuales.

## Baja de cuenta

La app invoca `DELETE /api/mobile/v1/auth/account` con `Authorization: Bearer <token Sanctum>`. Tras recibir `204 No Content`, detiene el seguimiento local, descarta la asociación local de notificaciones, limpia la sesión e intenta borrar los documentos, preferencias y caché de la cuenta. Con un error HTTP o una respuesta distinta de `204`, la pantalla muestra un error y omite la limpieza asociada a la baja.

El `204` confirma que el servidor completó la baja de la cuenta móvil, su identidad en Firebase Authentication del proyecto Mango y sus sesiones. La baja debe resolver también el seguimiento y los registros de notificaciones de esa cuenta. El flujo móvil de baja usa un único `DELETE` y realiza la limpieza local después de su confirmación. [Firebase Admin y usuarios](https://firebase.google.com/docs/auth/admin/manage-users) · [Gestión de sesiones Firebase](https://firebase.google.com/docs/auth/admin/manage-sessions)

## Avisos privados de documentos

Las dos rutas usan el prefijo `/api/mobile/v1` y la sesión autenticada de la app. La cuenta destinataria se obtiene del token Sanctum de la solicitud.

| Operación | Contrato del cliente |
|---|---|
| `PUT /auth/notification-installation` | Recibe `audience` y `token` en JSON. Se llama al iniciar o restaurar una sesión y al rotar el token FCM. La app genera `audience` como un identificador opaco de 32 caracteres hexadecimales en minúscula y lo conserva para esa sesión local. |
| `DELETE /auth/notification-installation/{audience}` | Solicita quitar esa asociación al cerrar sesión, mientras la app todavía dispone del token Sanctum. Si falla el desregistro remoto, la app igual descarta la asociación local y el aviso visible. |

El registro de prueba usa estos valores.

```json
{
  "audience": "d734a6bd092b45c7a81c4d62fa0b139e",
  "token": "TOKEN_FCM_DE_PRUEBA"
}
```

Enviar un mensaje FCM **data-only** al token registrado y usar como `audience` el valor de esa instalación. Mango genera un aviso genérico si el identificador coincide con la sesión local activa. Los detalles del documento se consultan en Inicio mediante la API autenticada. [Destinatarios por token en Firebase](https://firebase.google.com/docs/cloud-messaging/topic-messaging)

```json
{
  "message": {
    "token": "TOKEN_FCM_DE_PRUEBA",
    "data": {
      "type": "policy_document",
      "audience": "d734a6bd092b45c7a81c4d62fa0b139e"
    }
  }
}
```

**Compatibilidad de despliegue.** Para que el `4006` reciba avisos, el entorno debe tener las rutas de registro y un emisor que use tokens. Si el registro falla, el inicio de sesión y la consulta autenticada de documentos siguen disponibles. El `4006` descarta avisos del formato anterior que carecen de `audience`. Tras retirar el emisor de `account-{id}`, los clientes anteriores conservan la consulta de documentos desde Inicio.

## Flujos con el mismo contrato de servidor

| Flujo | Cambio en el cliente |
|---|---|
| Alertas del SMN | Mantiene el topic público `acp-ar`. Mango exige consentimiento y ubicación precisa permanente. El teléfono compara su ubicación con el polígono del aviso localmente. |
| SOS | En Android, se inicia con Mango visible y permiso preciso en uso. El servicio mantiene las rutas de inicio, envío de lotes con `update_secret` y revocación. Respeta `expires_at` y detiene el servicio frente a `404` o `410` al enviar posiciones. |
| Privacidad, copias de Android y build | El enlace de privacidad en Perfil apunta a `/privacy`. El saneamiento de logs, las exclusiones de copia y transferencia y el empaquetado Android se aplican en el cliente. |

## Qué verificar en la integración

1. Con una cuenta ficticia en dos dispositivos, completar la baja y comprobar el `204`, la invalidación de ambas sesiones y la limpieza local en el dispositivo que inició la baja.
2. Registrar dos instalaciones, rotar un token y cambiar de cuenta en un dispositivo. Confirmar que el push genérico llega a la sesión esperada y que un `audience` anterior queda descartado.

**Evidencia disponible.** Mango Mobile pasó 131 pruebas Flutter. El filtro de avisos por sesión tiene una prueba específica y el SOS con pantalla bloqueada se verificó contra un receptor HTTP local. El APK y el AAB se generaron desde el código de esta adecuación en `feat/assets-play-store`. La baja con Firebase y la entrega FCM se verifican en el entorno integrado. [Checklist de Mango Mobile](play-store-checklist.md#evidencia-local--7-de-diciembre-de-2026)
