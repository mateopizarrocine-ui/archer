# 02/12/2026 · CascarApp · Valentina Gomez a prueba vencida

Teo eligió **1** (hilo #monitor-cascara p1796155616002449): ya es alumna de la v3; Aye no quiere que siga en CascarApp ni con la IA.
Supabase `nwpusuytiagfsincbvwd`, `ca_usuario` id `b59c0cf7-0b98-4b14-91c6-78cc7c6ec404` (valentina.gomezbuenaventura@gmail.com).

Antes: plan `completo`, plan_hasta `2027-02-26 03:00:00+00`, prueba_hasta `null`, tv_hasta `null`, origen `revolucion-del-ocio`, alumno_id `296bbc39-2c91-4e47-a646-7b69971126fa`.
Después: plan `gratis`, plan_hasta `null`, prueba_hasta = momento del cambio (vencida). Con prueba_hasta cargada, `ca_prueba_cliente` no le vuelve a dar la prueba de cliente. No se borró nada (cuenta, plan, avances e historial quedan).

**Revertir:**
```sql
begin; select set_config('ca.interno','1',true);
update public.ca_usuario set plan='completo', plan_hasta='2027-02-26 03:00:00+00', prueba_hasta=null where id='b59c0cf7-0b98-4b14-91c6-78cc7c6ec404';
commit;
```
Ojo: si su venta vuelve a llegar desde Airtable por el camino normal, la app le puede volver a dar el plan completo.
