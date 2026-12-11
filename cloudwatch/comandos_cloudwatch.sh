#!/usr/bin/env bash
# =============================================================================
# CloudWatch - Andys Motors. Ejecutar BLOQUE A BLOQUE en AWS CloudShell (us-east-1).
# Documenta exactamente lo que se configuro (trazabilidad para la evaluacion).
# =============================================================================
LG="/andysmotors/app"                 # log group donde Docker envia los logs JSON
TAGS_LOGS="Proyecto=AndysMotors,Ambiente=lab,CentroCosto=CC-TI-OBS,Componente=logs,Responsable=TU_NOMBRE"

# --- 1) Log group con retencion de 7 dias (FinOps: no pagar almacenamiento infinito)
aws logs create-log-group --log-group-name "$LG" --tags "$TAGS_LOGS"
aws logs put-retention-policy --log-group-name "$LG" --retention-in-days 7

# --- 2) Metric filters: convierten lineas de log JSON en metricas personalizadas
# 2.1 Falla silenciosa: la agenda descarta el agendamiento (unica pista en logs)
aws logs put-metric-filter --log-group-name "$LG" \
  --filter-name "agenda-descartados" \
  --filter-pattern '{ $.mensaje = "agendamiento descartado sin persistir" }' \
  --metric-transformations metricName=AgendamientosDescartados,metricNamespace=AndysMotors/Negocio,metricValue=1,defaultValue=0,unit=Count
# 2.2 Lo que "ve" la infraestructura: la agenda responde 201 (sana o no)
aws logs put-metric-filter --log-group-name "$LG" \
  --filter-name "agenda-respondidos-201" \
  --filter-pattern '{ $.servicio = "agenda" && $.metodo = "POST" && $.ruta = "/api/agendamientos" && $.status = 201 }' \
  --metric-transformations metricName=AgendamientosRespondidos201,metricNamespace=AndysMotors/Negocio,metricValue=1,defaultValue=0,unit=Count
# 2.3 CRM: oportunidad sin cliente asociado
aws logs put-metric-filter --log-group-name "$LG" \
  --filter-name "crm-oportunidades-huerfanas" \
  --filter-pattern '{ $.mensaje = "oportunidad creada sin cliente asociado" }' \
  --metric-transformations metricName=OportunidadesHuerfanas,metricNamespace=AndysMotors/Negocio,metricValue=1,defaultValue=0,unit=Count
# 2.4 Errores 5xx en cualquier plataforma
aws logs put-metric-filter --log-group-name "$LG" \
  --filter-name "plataformas-5xx" \
  --filter-pattern '{ $.status >= 500 }' \
  --metric-transformations metricName=Errores5xx,metricNamespace=AndysMotors/Tecnico,metricValue=1,defaultValue=0,unit=Count
# 2.5 Latencia de pagos: el VALOR de la metrica es el campo duracion_ms del log
aws logs put-metric-filter --log-group-name "$LG" \
  --filter-name "pagos-latencia-ms" \
  --filter-pattern '{ $.servicio = "pagos" && $.ruta = "/api/pagos" }' \
  --metric-transformations 'metricName=LatenciaPagosMs,metricNamespace=AndysMotors/Tecnico,metricValue=$.duracion_ms,unit=Milliseconds'

# --- 3) SNS: canal de notificacion al soporte
TOPIC_ARN=$(aws sns create-topic --name andys-soporte-alertas \
  --tags Key=Proyecto,Value=AndysMotors Key=Ambiente,Value=lab Key=CentroCosto,Value=CC-TI-OBS Key=Componente,Value=alertas Key=Responsable,Value=TU_NOMBRE \
  --query TopicArn --output text)
aws sns subscribe --topic-arn "$TOPIC_ARN" --protocol email --notification-endpoint TU_CORREO@duocuc.cl
# -> CONFIRMAR la suscripcion desde el correo antes de seguir

# --- 4) Alarmas ligadas a las metricas personalizadas
# 4.1 Critica: >=1 agendamiento descartado en 2 de 3 minutos (SLO confirmacion 99 %)
aws cloudwatch put-metric-alarm --alarm-name "AndysMotors-Agenda-AgendamientosDescartados" \
  --alarm-description "Agenda responde 201 pero no persiste. Ver Logs Insights por request_id. Runbook: README sec. Alarmas" \
  --namespace AndysMotors/Negocio --metric-name AgendamientosDescartados \
  --statistic Sum --period 60 --evaluation-periods 3 --datapoints-to-alarm 2 \
  --threshold 1 --comparison-operator GreaterThanOrEqualToThreshold \
  --treat-missing-data notBreaching \
  --alarm-actions "$TOPIC_ARN" --ok-actions "$TOPIC_ARN" \
  --tags Key=Proyecto,Value=AndysMotors Key=CentroCosto,Value=CC-TI-OBS Key=Componente,Value=alertas Key=Severidad,Value=critica
# 4.2 Errores 5xx: >=5 en 1 minuto (SLO < 1 % de errores en horario comercial)
aws cloudwatch put-metric-alarm --alarm-name "AndysMotors-Plataformas-Errores5xx" \
  --namespace AndysMotors/Tecnico --metric-name Errores5xx \
  --statistic Sum --period 60 --evaluation-periods 2 --datapoints-to-alarm 2 \
  --threshold 5 --comparison-operator GreaterThanOrEqualToThreshold \
  --treat-missing-data notBreaching --alarm-actions "$TOPIC_ARN" \
  --tags Key=Proyecto,Value=AndysMotors Key=CentroCosto,Value=CC-TI-OBS Key=Componente,Value=alertas Key=Severidad,Value=critica
# 4.3 Latencia de pagos: promedio > 2000 ms en 2 de 3 minutos
aws cloudwatch put-metric-alarm --alarm-name "AndysMotors-Pagos-LatenciaAlta" \
  --namespace AndysMotors/Tecnico --metric-name LatenciaPagosMs \
  --statistic Average --period 60 --evaluation-periods 3 --datapoints-to-alarm 2 \
  --threshold 2000 --comparison-operator GreaterThanThreshold \
  --treat-missing-data notBreaching --alarm-actions "$TOPIC_ARN" \
  --tags Key=Proyecto,Value=AndysMotors Key=CentroCosto,Value=CC-TI-OBS Key=Componente,Value=alertas Key=Severidad,Value=alta

# --- 5) Dashboard unificado (reemplazar ID_INSTANCIA_APP e ID_CUENTA antes)
aws cloudwatch put-dashboard --dashboard-name AndysMotors-Incidente-Centralizado \
  --dashboard-body file://dashboard.json
