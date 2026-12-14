# La Cáscara APP · recorrido publicado · 13/12/2026

Estado: PUBLICADO en app.cascaraco.com (deployment `6e192dd1-0168-5caf-b6d6-d29dfa58b1ac`).

Teo aprobó publicar el recorrido que estaba en vista previa, con dos tablas nuevas y los textos
de los checks tal como estaban (sin revisión de Aye). Check-ins afuera.
Antecedente: `2026-11-28-cascara-app-recorrido.md`.

## Código (Lovable 6e02f965-6efe-4925-abf8-566bbe487579)

- Antes: main `035546f0aed2fa40a3b22abff2811473194cfa0f`. Main no había avanzado: sin choques.
- Ahora: main `3570f2ba0d52c11954793c1634c20895aeedb199` (borrador `drft_01m8g4zaxre4c9w65qkw9ke2fq`, aceptado).
- Commits de hoy: `0a0dae03` arreglo del autoguardado (React #185) · `19744d98` versión definitiva · `3570f2ba` avisos sin conexión.
- Nuevos: `src/components/recorrido/`, `src/hooks/use-recorrido-extra.ts`, `src/lib/recorrido-extra.ts` (+ test), `src/lib/checks-guia.ts`.
- Tocados: `MobileApp.tsx`, `ActividadContent.tsx`, `RoadmapWindowBody.tsx`, `recorrido.tsx`, `use-autoguardado.ts`, `AGENTS.md`, `roadmap.md`.
- `logrado` es un dato aparte de `superado`: un módulo sin actividades sólo cuenta para el sello y el
  testimonio si tiene el cierre completo en `cierre_fase` (no alcanza un borrador ni un desbloqueo manual).
  Progreso y desbloqueos no cambiaron.
- Claves de los checks (`c1`, `c2`…): se guardan en la base. Se puede cambiar el texto, nunca reutilizar ni renumerar la clave.

## Base (nwpusuytiagfsincbvwd)

Migración `cascara_app_testimonio_actividad_check` (el SQL completo queda en el historial de migraciones de Supabase):

- `testimonio`: alumno_id, modulo_id, texto, video_url, permiso_uso, fechas. Único alumno + módulo.
- `actividad_check`: alumno_id, actividad_id, clave, hecho, fechas. Único alumno + actividad + clave.
- Permisos: anon nada; alumno lee, crea y edita lo suyo (sin borrar); staff sólo lee todo (`is_staff()`).
- Nada existente se modificó. Al publicar, las dos tablas tenían 0 filas.

## Cómo revertir

1. **App:** en Lovable, historial del proyecto → restaurar la versión `035546f0` → Publicar.
   Eso también saca el arreglo del autoguardado; para conservarlo, volver a aplicar sólo `0a0dae03`.
2. **Base:** no hace falta tocarla; la versión vieja ignora estas tablas. Si se quieren quitar, exportarlas
   primero (tienen lo que cargaron los alumnos) y recién ahí:
   `drop table public.testimonio; drop table public.actividad_check;`
