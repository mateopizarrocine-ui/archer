# Cerebro · Alerta de silencio por cliente (n8n) — 09/12/2026

Pedido de Teo. Flujo nuevo en n8n (cascara.app.n8n.cloud), creado por Archer · Apps. **Quedó INACTIVO (sin publicar).**

- **Id:** `XX4asbKDj3XQVjS3`
- **Link:** https://cascara.app.n8n.cloud/workflow/XX4asbKDj3XQVjS3
- **Proyecto:** Cáscara Collective (personal de info@cascaraco.com), sin carpeta, igual que los otros Cerebro.
- **Flujo de errores:** «Cerebro · Alarma de errores → #alarmas-operaciones-app» (`kub9h6Xkb1qnwg6P`).
- **Zona horaria del flujo:** America/Argentina/Buenos_Aires.
- **Credenciales (las mismas de los otros Cerebro, ninguna nueva):** Supabase `Supabase account` (qgBa1OGznRgpYZrw) y Slack `Slack account` (nU3QqvKDU3AXTyIG, el bot del Cerebro).

## Qué hace

Lunes a viernes a las 9:00 (hora Argentina):

1. **Envío de hoy / ¿Ya salió hoy?** — busca en `public.alertas_log` una fila con `tipo = 'silencio'` y `clave = <fecha de hoy ARG, yyyy-mm-dd>`. Si existe, corta (no manda dos veces el mismo día).
2. **Clientes** — `public.clientes` con estado `activo` u `onboarding` y `slack_canal` cargado (solo lectura). Pausado, signoff y cerrado quedan afuera.
3. **Cartas activas** — `public.asignaciones` con estado `activa` + `public.cartas` (código y nombre). Estado que se muestra: `en revisión`, `con feedback`, `para revisar en llamada`, `aprobada`; si no hay revisión, `entregada` o `en curso`.
4. **Próximas sesiones** — `public.sesiones` con fecha futura y estado distinto de `cancelada`; la primera de cada cliente. Si no hay: «sin sesión agendada».
5. **Equipo autorizado** — mails de `public.equipo_autorizado`.
6. **Slack (bot del Cerebro)** — lista de canales y usuarios, historial de los últimos 10 días de cada canal y las respuestas en hilo.
   - Mensaje del cliente = no es de un bot ni de alguien del equipo. Equipo = mail en `equipo_autorizado`, mail `@cascaraco.com` o miembro pleno del workspace de Cáscara (no invitado ni externo).
   - Si el bot no ve el canal o no está adentro, se saltea y va al pie: «Sin acceso: #cf-…».
7. **Armar resumen** — cuenta los días hábiles (lun–vie) desde el último mensaje del cliente. 2 o más entra; 4 o más va como urgente. Si no escribió nada en los 10 días, entra como urgente con «no escribió en los últimos 10 días».
   Por cada caso: cliente, días, su último mensaje (hasta 150 caracteres), quién escribió último («esperamos respuesta suya» / «le debemos contestar»), carta activa y su estado, próxima sesión. Urgentes primero.
   Si no hay casos, no sigue (no manda nada ni registra).
8. **Avisar en #alarmas-operaciones-app** (C0C5KE5QWS0) — UN mensaje mencionando a Aye (U0C3L3ZTV38); si hay algún urgente, también a Facu (U08QM60TVFC).
9. **¿Salió bien?** — si Slack no lo aceptó, falla (salta la alarma de errores) y no registra.
10. **Registrar envío en alertas_log** — inserta `{tipo: 'silencio', clave: <fecha>, fecha: <fecha>, payload: {casos, sin_acceso, ts, canal}}`.

## Prueba (09/12/2026, ~22:07 del 08/12 hora ARG)

Ejecuciones manuales 2107 y 2108 con «Avisar…», «¿Salió bien?» y «Registrar envío…» **desactivados**: no salió nada a Slack ni se escribió en `alertas_log` (verificado: 0 filas tipo silencio). Después se volvieron a activar esos tres nodos; el flujo sigue sin publicar.
Resultado: 15 casos (11 urgentes), 12 canales sin acceso.

## Cómo activarlo

En n8n: abrir el flujo → botón **Publish** (o el interruptor Active). Desde ahí corre solo lun–vie 9:00.
Para probarlo a mano sin mandar: desactivar «Avisar en #alarmas-operaciones-app», «¿Salió bien?» y «Registrar envío en alertas_log», ejecutar, y volver a activarlos.

## Cómo apagarlo o borrarlo

- **Apagar:** abrir el flujo → **Unpublish** (o apagar el interruptor Active). No toca ningún otro flujo.
- **Borrar:** menú del flujo (⋯) → Archive / Delete. No creó tablas ni columnas; solo escribe filas `tipo = 'silencio'` en `alertas_log`. Para limpiar esas filas (si se quisiera): `delete from public.alertas_log where tipo = 'silencio';` (borra para siempre; pedírselo a Teo antes).
