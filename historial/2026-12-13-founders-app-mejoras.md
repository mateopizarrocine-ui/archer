# Founders App · 4 mejoras aprobadas por Teo (13/12/2026)

Supabase `hklrjudyhgprzgvfwuph` · Lovable `34de3ead-dd89-4ae6-9ef1-556c4873a2e2` (foundersapp.cascaraco.com).
Sirve para revertir. No hay secretos ni llaves en este archivo.

Versión de la app antes de empezar: commit `38b16b852ebc6699635eaaa8bb1a6a8069512f43` (publicado lo mismo que `54c684b171ebdd64641248f773ec54f93568fbdb`, del 03/12).

---

## 1. Alerta diaria de Slack sin «callados»

**Estado: PUBLICADO el 13/12 (Teo lo aprobó en el chat).** Falta el webhook de Slack: sin eso no manda nada.

- **Prendida el 14/12:** Teo cargó el link de Slack (app «DESK Monitor») y la primera alerta salió en #alarmas-operaciones-app. La cuenta «Demo · Founders App» salió de la alerta el 14/12 (lo aprobó Teo): commit `b307d83e` (antes `b877b39f`), publicado en el deploy `5e9c13d1-e3f4-5219-bcfa-23817bda78aa`. Otras cuentas de prueba se suman en `CLIENTES_DE_PRUEBA`, en `src/lib/alertas.ts`. Los clientes Group pueden aparecer antes de cumplir 15 días.
- Commit `5643f8b7e8e774b5e74b93d953653d6fae083646` («Quité callados de alerta Slack»).
- Archivos: `src/lib/alertas.ts`, `src/lib/alertas.server.ts`, `src/lib/alertas.test.ts`, `src/routes/admin/integraciones.tsx` (sólo el bloque «Alertas en Slack»).
- Antes: el mensaje sumaba `🤫 N callados hace 14+ días: …` (clientes con carta activa y sin tocar `respuestas` en 14 días; filas `tipo = 'callado'` en `alertas_log`).
- Quedan: entregas sin revisar hace más de 2 días hábiles y 1:1 sin usar hace 15+ días. El cron (`alertas-equipo-diarias`, 13:00 UTC) no cambió.
- No se tocó «Cerebro · Alerta de silencio por cliente» (n8n `XX4asbKDj3XQVjS3`).
- En el mismo tramo Lovable actualizó solo `src/integrations/supabase/previewAuthStorage.ts` (archivo automático; sólo actúa dentro del editor de Lovable, no en la app publicada).

Para revertir: en Lovable → historial, volver a la versión `54c684b` y publicar; o pedirle a Lovable «deshacé el commit 5643f8b» y publicar.


---

## 2. Mail al founder por devolución nueva

**Estado: PRENDIDO el 14/12 (Teo lo aprobó en el chat).** La llave de Resend la cargó Teo en Supabase. Edge function `aviso-devolucion` versión 5: asunto con autor y título, resumen, temas, link directo (`?d=<id>`) y próximos pasos. Diseño simple a propósito: con logo, fondos y tablas, en la prueba Gmail lo mandó a Promociones. Va solo al mail de la ficha del cliente, aunque haya varias cuentas. Sale solo para devoluciones creadas después de prenderlo.

- Migración `mail_founder_devolucion_nueva`. Todo nuevo; lo único que se agrega a algo existente es el trigger `trg_mail_devolucion` (AFTER INSERT) en `devoluciones`. Antes no existía.
- Tablas `mail_devolucion_config` y `mail_devoluciones`; funciones `cliente_recibe_mail_devolucion`, `pedir_mail_devolucion`, `mail_devolucion_nueva`, `reclamar_mail_devolucion`, `marcar_mail_devolucion`; edge function `aviso-devolucion`.

Prender (con `RESEND_API_KEY` ya cargada): `update public.mail_devolucion_config set activo = true, activado_en = now() where id;`
Apagar: `update public.mail_devolucion_config set activo = false where id;`
Revertir: `drop trigger trg_mail_devolucion on public.devoluciones;` (las tablas y la edge function pueden quedar sin uso).

---

## 3. Preguntas frecuentes

**Estado: VISTA PREVIA, sin publicar.** Borrador de Lovable `drft_01m9q4k23ffnqb14qgaxmcj108`, commit `589e20d3d21417c98456dad0feab7e8dd5fd3fa1`.

- Nuevos: `src/data/preguntas.ts`, `src/routes/app/preguntas.tsx`. Cambian: `src/routes/app/route.tsx` (ítem de menú), `src/lib/planes.ts` y su test (la sección sigue abierta para Group después del cierre). Se regeneraron solos `routeTree.gen.ts` y `types.ts`.
- 16 preguntas, 7 con «Falta respuesta».

Revertir: rechazar el borrador en Lovable. No toca main ni la base.

---

## 4. Conexión de solo lectura para IA

**Estado: PUBLICADO el 13/12 (Teo lo aprobó en el chat), commit `dfef9b3`. Sin ninguna llave activa hasta que Aye cree la suya.**

- Migración `ia_lectura_llaves_y_consulta`. Todo nuevo, no cambia tablas existentes: tablas `ia_llaves` (sólo hash), `ia_tokens` (sólo hash), `ia_uso` (registro), con RLS y sin permisos directos; funciones `ia_hash`, `ia_limpiar`, `ia_datos` (STABLE: no puede escribir), `ia_consultar`, `ia_crear_llave`, `ia_listar_llaves`, `ia_revocar_llave`, `ia_autorizar`, `ia_canjear`.
- Edge function `ia-lectura` (usa la clave pública, no la de servicio).
- Pantallas: borrador `drft_01m9q5fqymfygb1k4sp7cs0gb5`, commit `dfef9b303b1cc0b724ca9400a250978d85310b3c`: `src/components/conexion-ia.tsx`, `src/lib/conexion-ia.ts` y test, `src/routes/conectar-ia.tsx`, `src/routes/[.]well-known/oauth-authorization-server.ts`, y 4 líneas en `src/routes/admin/integraciones.tsx`.
- Quedó una fila de prueba ya cortada: «PRUEBA Archer (cortar)».

Cortar todo ya: `update public.ia_llaves set revocada_en = now() where revocada_en is null;`
Revertir: lo anterior, rechazar el borrador (o deshacer su commit si ya se aceptó) y
`revoke execute on function public.ia_consultar(text,text,jsonb), public.ia_autorizar(text,text,text), public.ia_canjear(text,text,text,text) from anon, authenticated;`
