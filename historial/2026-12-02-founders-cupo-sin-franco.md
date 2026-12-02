# 02/12/2026 · Founders App · las sesiones con Franco no cuentan para el cupo

Teo eligió **2** (hilo #monitor-cascara p1796043663073329): las sesiones con Franco no descuentan del cupo mensual; las de Facu siguen con su límite.
Supabase Founders App `hklrjudyhgprzgvfwuph`, vista `public.cupo_sesiones`. Franco = `dirigio_id 24b779fe-33e8-4ea2-be2c-129128982b40` (9 sesiones 1:1 y 1 onboarding a hoy).

Cambio: en el `LEFT JOIN sesiones` se suma `AND s.dirigio_id IS DISTINCT FROM '24b779fe-33e8-4ea2-be2c-129128982b40'::uuid`. Nada más; mismas columnas.

**Revertir:** volver a crear la vista con la definición anterior (abajo).

```sql
CREATE OR REPLACE VIEW public.cupo_sesiones AS
 WITH base AS (
         SELECT c.id AS cliente_id, c.slug, c.nombre, c.fecha_inicio, c.fecha_fin, c.plan,
                CASE WHEN c.plan = 'group'::text THEN 3 ELSE c.sesiones_por_ciclo END AS cupo,
                CASE WHEN c.plan = 'group'::text THEN 90 ELSE c.dias_por_ciclo END AS dias,
                CASE WHEN c.plan = 'group'::text THEN 1 ELSE GREATEST(0, CURRENT_DATE - c.fecha_inicio) / c.dias_por_ciclo + 1 END AS ciclo
           FROM clientes c
          WHERE c.fecha_inicio IS NOT NULL AND (c.estado = ANY (ARRAY['activo'::estado_cliente, 'onboarding'::estado_cliente]))
        ), rango AS (
         SELECT b.cliente_id, b.slug, b.nombre, b.fecha_inicio, b.fecha_fin, b.plan, b.cupo, b.dias, b.ciclo,
                CASE WHEN b.plan = 'group'::text THEN LEAST(b.fecha_inicio - 30, COALESCE(b.fecha_fin, b.fecha_inicio + 89) - 119)
                     ELSE b.fecha_inicio + (b.ciclo - 1) * b.dias END AS ciclo_inicio,
                CASE WHEN b.plan = 'group'::text THEN COALESCE(b.fecha_fin, b.fecha_inicio + 89)
                     ELSE b.fecha_inicio + b.ciclo * b.dias - 1 END AS ciclo_fin
           FROM base b
        )
 SELECT r.cliente_id, r.slug, r.nombre, r.ciclo, r.ciclo_inicio, r.ciclo_fin, r.cupo,
    count(s.id) FILTER (WHERE s.estado = 'realizada'::text) AS realizadas,
    count(s.id) FILTER (WHERE s.estado = 'agendada'::text) AS agendadas,
    count(s.id) AS usadas,
    GREATEST(r.cupo - count(s.id), 0::bigint) AS restantes,
    count(s.id) > r.cupo AS excedido,
    r.ciclo_fin - CURRENT_DATE AS dias_restantes_ciclo,
    r.plan,
    CASE WHEN r.plan = 'group'::text THEN 'total'::text ELSE 'ciclo'::text END AS modelo
   FROM rango r
     LEFT JOIN sesiones s ON s.cliente_id = r.cliente_id AND (s.tipo = '1:1'::text OR r.plan = 'group'::text AND s.tipo = 'onboarding'::text) AND (s.estado = ANY (ARRAY['agendada'::text, 'realizada'::text])) AND s.fecha::date >= r.ciclo_inicio AND s.fecha::date <= r.ciclo_fin
  GROUP BY r.cliente_id, r.slug, r.nombre, r.ciclo, r.ciclo_inicio, r.ciclo_fin, r.cupo, r.plan;
```
