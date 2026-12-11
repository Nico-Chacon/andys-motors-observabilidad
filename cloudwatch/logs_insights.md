# Consultas CloudWatch Logs Insights (log group /andysmotors/app)

1. Eventos de advertencia/error recientes
```
fields @timestamp, servicio, nivel, mensaje, request_id
| filter nivel in ["warn","error"]
| sort @timestamp desc
| limit 50
```
2. Agendamientos descartados por minuto y sucursal
```
filter mensaje = "agendamiento descartado sin persistir"
| stats count(*) as descartados by bin(1m), sucursal
```
3. Trazabilidad de UNA transaccion (pegar un request_id de la consulta 1)
```
fields @timestamp, servicio, mensaje, ruta, status, duracion_ms
| filter request_id = "PEGAR_REQUEST_ID"
| sort @timestamp asc
```
4. Latencia de pagos p95 por minuto
```
filter servicio = "pagos" and ruta = "/api/pagos"
| stats avg(duracion_ms) as promedio_ms, pct(duracion_ms, 95) as p95_ms by bin(1m)
```
