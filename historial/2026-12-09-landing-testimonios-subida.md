# 09/12/2026 · La Cáscara v3 (landing) · subida múltiple de testimonios en video

Teo aprobó la **opción 1**: una pantalla en /admin para que Aye suba varios videos de testimonio de una, sin tener que subirlos uno por uno.
Proyecto de Lovable «La Cáscara v3» `e54d4a50-21ae-4506-a2c4-e01e9c5c99eb` · publicada en https://la.cascaraco.com (y https://cascarav3.lovable.app).

## Qué cambió (commit `f0138039e2da47751d583a749835f3c3ee670fb9`, el anterior es `e5eb7511e18bef18efb342de88f5c35c72a41437`)

- **Nuevo** `src/lib/testimonios-admin.functions.ts`: dos funciones de servidor, solo para quien tenga el rol `admin` en `user_roles` (el mismo chequeo que el resto de /admin).
  - `listTestimonioFilesAdmin`: lista hasta 500 archivos del bucket `testimoniovideo` (nombre, tamaño y fecha).
  - `createTestimonioUploadUrls`: recibe hasta 50 nombres (.mp4/.mov/.webm/.m4v, sin carpetas ni «..»). Si el nombre ya existe responde `exists: true` y no da URL (no se pisa nada). Si no existe, genera una URL firmada de subida de un solo uso (`createSignedUploadUrl`, sin upsert).
- **Nuevo** `src/components/admin/TestimoniosUploadPanel.tsx`: zona de arrastrar y soltar más el botón «Elegir videos» (multiple, `accept="video/*"`). Sube de a 3 en paralelo con PUT directo a la URL firmada y muestra una barra de progreso por archivo con su estado: en cola, subiendo %, listo, error, o «Ya existe…». Debajo va la lista de videos ya cargados, con el botón «Actualizar». No tiene botón para borrar.
- `src/routes/_authenticated/admin.tsx`: +5 líneas, la pestaña nueva «Testimonios en video». Las otras pestañas no se tocaron.
- `src/lib/testimonios.functions.ts`: el límite del carrusel pasa de 100 a 500 (`.list("", { limit: 500, ... })`).

No se tocó: `src/routes/api/public/calendly.ts`, `src/lib/automation-*.ts` (tampoco `automation.functions.ts`), Tracker/Calendly/booking/Airtable, secretos, variables de entorno, políticas de storage, RLS ni la base. No hizo falta cambiar permisos del bucket: la subida usa URLs firmadas que se generan en el servidor después de verificar que quien sube es admin.

Deploy: `84e8cd12-bc0c-559b-8249-e10db5ef4734` (09/12/2026).

## Cómo revertir

En Lovable (editor del proyecto → historial), restaurar la versión `e5eb7511` («Ajusté setters y fallback») y volver a publicar. O pedirle a Lovable: «borrá `src/lib/testimonios-admin.functions.ts` y `src/components/admin/TestimoniosUploadPanel.tsx`, sacá la pestaña "Testimonios en video" de admin.tsx y volvé el límite de testimonios.functions.ts a 100», y publicar.
Los videos que se hayan subido mientras tanto quedan en el bucket (revertir no los borra).

## 09/12 · REVERTIDO (Teo: el wall of love es el panel de DESK, nada en Lovable)
- Lovable commit `c715150beb89ce9b497486954853441de353ef7c`: los 4 archivos quedaron como en `e5eb7511` (pestaña borrada, límite del carrusel de vuelta a 100). Deploy `045fdd01-42e7-5b73-b3ba-ff0f5ccba91f`.
- El pedido real pasó a Archer · Desk: hq_feedback `9c96f998-0e9d-4f42-8b9b-de126c08f3ac` (Programa → Casos de éxito → 💛 Wall of love, subir varios videos de una).
