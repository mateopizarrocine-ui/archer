# 13/12/2026 · CascarApp · las actividades aceptan PDF (cambio en la base)

Teo eligió **1** (hilo #cascarapp-updates p1796479510864149). Supabase `nwpusuytiagfsincbvwd`, bucket privado `ca-evidencias`.
Es la migración del PR #72 (`20261205000100_cascarapp_evidencias_pdf.sql`): solo suma `application/pdf` a los tipos permitidos. Tamaño (50 MB), permisos y archivos quedan igual.
La app recién deja elegir PDF cuando se publica el PR #72.

**Revertir:**
```sql
update storage.buckets set allowed_mime_types = array['image/jpeg','image/webp','image/png','video/mp4','video/quicktime','video/webm'] where id='ca-evidencias';
```
