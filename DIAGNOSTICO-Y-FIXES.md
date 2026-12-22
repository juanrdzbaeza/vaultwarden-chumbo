# Diagnóstico y Fixes — chumbo Vault
## Problemas Detectados ✅ CORREGIDOS
### 1. **Permisos de Archivos Incorrectos en Docker** 🔴 CRÍTICO
**Síntoma:** Errores 403 Forbidden al intentar servir CSS y logo
**Causa:** Los archivos se copiaban al contenedor pero no se cambiaba el propietario a `nginx`
**Fix:** Dockerfile actualizado con:
```dockerfile
chown -R nginx:nginx /etc/nginx/chumbo-static /start.sh
```
### 2. **Sub-filter Conflictivo** 🟡 IMPORTANTE
**Síntoma:** Títulos duplicados o inyecciones CSS inconsistentes
**Causa:** Múltiples `sub_filter` para los mismos elementos con `sub_filter_once off`
**Fix:** 
- Cambié `sub_filter_once off` → `sub_filter_once on`
- Reorganicé inyección: ahora inyecta CSS en `<head>` directamente
### 3. **Compresión Gzip Bloquea Sub-filter** 🟡 IMPORTANTE
**Síntoma:** CSS no se inyecta en algunas páginas
**Causa:** Si Vaultwarden comprime con gzip, nginx no puede ver el contenido para hacer `sub_filter`
**Fix:** Añadido `Accept-Encoding: ""` para pedir sin compresión
### 4. **WebSocket Incompleto** 🟡 IMPORTANTE
**Síntoma:** Notificaciones en tiempo real no funcionan
**Causa:** Headers de WebSocket mal configurados
**Fix:** Mejorado `/notifications/hub` con headers adicionales y timeouts de 90s
### 5. **Script start.sh Sin Validación** 🟡 IMPORTANTE
**Síntoma:** Fallos silenciosos si falta una variable de entorno
**Causa:** No hay validación ni mensajes de error claros
**Fix:** Mejorado script con validación de variables y `nginx -t` antes de iniciar
---
## Checklist para Railway 📋
- [ ] **Redeploy de `vault-proxy`** después del git push
- [ ] **Verificar VAULT_UPSTREAM** = `${{vaultwarden.RAILWAY_PRIVATE_DOMAIN}}`
- [ ] **Verificar PORT** = `8080`
- [ ] **Verificar volumen en vaultwarden** → Mount path: `/data`
- [ ] **Verificar DOMAIN en vaultwarden** → debe ser URL pública del proxy
---
## Resumen de Cambios 📝
| Archivo | Cambios |
|---------|---------|
| `Dockerfile` | ✅ Permisos: `chown -R nginx:nginx` para archivos estáticos y start.sh |
| `start.sh` | ✅ Validación de env vars, `nginx -t`, mejor logging |
| `nginx/nginx.conf.template` | ✅ Gzip config, WebSocket mejorado, sub_filter reorganizado |
---
**Updated:** 2026-12-22  
**Status:** ✅ Listo para desplegar
