# 502 Bad Gateway — Debugging
## ⚠️ Error Detectado
```
POST https://vaultwarden.chumbo.io/identity/accounts/prelogin/password 502 (Bad Gateway)
GET https://vaultwarden.chumbo.io/api/devices/knowndevice 502 (Bad Gateway)
```
**Significa:** El nginx proxy recibe la petición pero NO puede conectar con el backend Vaultwarden.
---
## 🔍 Debugging en Railway
### Paso 1 — Ver los logs del proxy
Railway → `chumbo-vault` → `vault-proxy` → Deployments → último deployment → **View Logs**
**Busca líneas como:**
```
[chumbo-vault-proxy] VAULT_UPSTREAM → vaultwarden-xxx...
[chumbo-vault-proxy] Iniciando nginx...
[chumbo-vault-proxy] Intentará conectar a:
[chumbo-vault-proxy]   - vaultwarden-xxx:80 (principal)
[chumbo-vault-proxy]   - vaultwarden-xxx:8000 (fallback)
[chumbo-vault-proxy]   - vaultwarden-xxx:3000 (fallback)
```
**Si ves:**
- ✅ Las líneas de arriba → configuración correcta, el problema es el backend
- ❌ La variable está vacía → ver **Paso 2**
---
### Paso 2 — Verificar VAULT_UPSTREAM en Railway
Railway → `chumbo-vault` → `vault-proxy` → Variables
**La variable debe ser:**
```
VAULT_UPSTREAM=${{vaultwarden.RAILWAY_PRIVATE_DOMAIN}}
PORT=8080
```
**Si está vacía o mal configurada:**
1. Edita la variable
2. Redeploy
3. Ver logs nuevamente
---
### Paso 3 — Verificar que Vaultwarden está corriendo
Railway → `chumbo-vault` → `vaultwarden` → Deployments
**Busca:**
- ✅ Status: "Running"
- ✅ Logs sin errores críticos
Si está rojo o dice "Crashed" → el servicio vaultwarden está fallando
---
### Paso 4 — Revisar la URL pública
Railway → `chumbo-vault` → `vault-proxy` → Networking → Domain
Debe ser: `https://vaultwarden-xxx.up.railway.app`
**Verifica en Vaultwarden:**
Railway → `chumbo-vault` → `vaultwarden` → Variables → `DOMAIN`
Debe coincidir con la URL pública del proxy.
---
## 🛠️ Soluciones Rápidas
### Si los logs dicen "Conexión rechazada"
1. Railway → `vaultwarden` → Networking
2. ¿Qué puertos expone? (por defecto 80 + 3012)
3. Si es diferente, edita `nginx.conf.template`:
```nginx
upstream vault_backend {
  server ${VAULT_UPSTREAM}:PUERTO_REAL max_fails=2 fail_timeout=5s;
  ...
}
```
---
### Si el error persiste
**Reinicio completo:**
1. Railway → `vault-proxy` → Redeploy
2. Espera 1 minuto
3. Railway → `vaultwarden` → Restart
4. Espera 2 minutos
5. Prueba nuevamente
---
## 📋 Checklist
- [ ] Logs de `vault-proxy` muestran VAULT_UPSTREAM no vacío
- [ ] `vaultwarden` servicio está en estado "Running"
- [ ] `DOMAIN` en vaultwarden = URL pública del proxy
- [ ] Ports en vaultwarden = 80 (web) + 3012 (websocket)
- [ ] Ambos servicios tienen volumen `/data` asignado
---
**Updated:** 2026-12-22
**Changes:**
- Logs más verbosos (error_log level = info)
- Upstream intenta 3 puertos: 80, 8000, 3000
- start.sh muestra URL y puertos al iniciar
- Timeouts aumentados para failover
