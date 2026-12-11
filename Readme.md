# Plan de Implementación de Observabilidad y FinOps — Andys Motors (EFT ADY1103)

**Evaluación Final Transversal (EFT) — Monitoreo y Observabilidad (ADY1103)**  
**Institución:** Duoc UC    
**Rol:** Implementación de infraestructura, monitoreo y observabilidad  
**Proyecto:** Andys Motors  
**Entorno:** AWS Academy Learner Lab  
**Región:** us-east-1  
**Repositorio:** andys-motors-observabilidad

---

# Declaración de uso de Inteligencia Artificial

Para el desarrollo de este proyecto se utilizaron herramientas de Inteligencia Artificial como apoyo técnico y metodológico durante las distintas etapas de implementación.

**Herramienta utilizada:** ChatGPT (OpenAI).

**Propósito específico:**

- Orientación para el aprovisionamiento y configuración de recursos AWS.
- Asistencia en la implementación de Docker y Docker Compose.
- Revisión de configuraciones de Prometheus y Grafana.
- Construcción y validación de consultas PromQL.
- Configuración de CloudWatch Logs, filtros métricos, alarmas y SNS.
- Análisis de métricas de infraestructura y negocio.
- Apoyo en la organización de las fases de trabajo y documentación técnica.
- Revisión de configuraciones FinOps y etiquetado de recursos.

**Autoría operativa:** La creación y configuración de los recursos en AWS Academy Learner Lab, ejecución de comandos, despliegue de contenedores, configuración de servicios, validación de endpoints, creación de dashboards, pruebas de alarmas y comprobación de notificaciones fueron realizados personalmente por el estudiante.

La Inteligencia Artificial fue utilizada como herramienta de apoyo, sin sustituir la ejecución práctica ni la validación de los resultados.

---

# 1. Introducción

Andys Motors es un entorno de demostración de una plataforma automotriz compuesta por diferentes servicios que permiten representar procesos comerciales y operativos de una empresa.

El proyecto contempla seis plataformas principales:

- **Web:** sitio principal y acceso a las funcionalidades.
- **Agenda:** gestión de agendamientos.
- **CRM:** administración de clientes y oportunidades comerciales.
- **Stock:** consulta de inventario.
- **Pagos:** procesamiento de pagos.
- **Gateway:** servicio de comunicación con el proveedor externo.

Estas plataformas utilizan una base de datos PostgreSQL y se encuentran integradas mediante una arquitectura basada en contenedores Docker.

El objetivo de este trabajo fue implementar una solución de monitoreo y observabilidad que permitiera conocer el estado de los servicios, visualizar métricas de rendimiento, supervisar la infraestructura y centralizar eventos relevantes mediante servicios de AWS.

La solución fue desarrollada utilizando dos instancias EC2, separando la aplicación principal de la infraestructura de monitoreo.

# 2. Planteamiento del problema

Una infraestructura compuesta por múltiples servicios requiere mecanismos que permitan identificar problemas técnicos y operativos antes de que afecten el funcionamiento general de la aplicación.

La revisión manual de los servicios o la comprobación individual de sus endpoints no resulta suficiente para obtener una visión completa del sistema.

Por esta razón, se implementó una arquitectura de observabilidad que permite recopilar información sobre:

- Disponibilidad de los servicios.
- Cantidad de solicitudes HTTP.
- Códigos de respuesta.
- Latencia de las aplicaciones.
- Uso de CPU y memoria.
- Estado del almacenamiento.
- Actividad de PostgreSQL.
- Estado de HAProxy.
- Eventos registrados en CloudWatch.
- Alertas y notificaciones automáticas.

El proyecto busca centralizar esta información y facilitar la identificación de anomalías mediante herramientas de monitoreo.

# 3. Objetivos de la solución

## 3.1 Objetivo general

Implementar una infraestructura de monitoreo y observabilidad para Andys Motors utilizando herramientas de código abierto y servicios administrados de AWS.

## 3.2 Objetivos específicos

1. Desplegar las plataformas de Andys Motors mediante Docker Compose.
2. Separar la infraestructura de aplicación y monitoreo en dos instancias EC2.
3. Implementar Prometheus para la recopilación de métricas.
4. Incorporar exporters para supervisar infraestructura y PostgreSQL.
5. Configurar Grafana para visualizar métricas mediante dashboards.
6. Implementar consultas PromQL para analizar disponibilidad, tráfico, latencia y rendimiento.
7. Centralizar logs mediante AWS CloudWatch Logs.
8. Configurar filtros métricos para transformar eventos en métricas personalizadas.
9. Implementar alarmas CloudWatch y notificaciones mediante Amazon SNS.
10. Aplicar etiquetado de recursos AWS para facilitar su identificación y clasificación FinOps.
11. Documentar las configuraciones y resultados obtenidos durante la implementación.

# 4. Desarrollo de la solución

## 4.1 Arquitectura implementada

Se implementó una arquitectura distribuida sobre dos instancias EC2 dentro de AWS Academy Learner Lab, región us-east-1.

### Instancia 1: andys-app

**Tipo:** EC2 t3.medium  
**Sistema operativo:** Amazon Linux 2023  
**Almacenamiento:** 20 GB gp3  
**Función:** alojamiento de las plataformas de Andys Motors.

Servicios desplegados:

| Servicio | Función |
|---|---|
| Web API | Aplicación web |
| Agenda API | Gestión de agendamientos |
| CRM API | Gestión de clientes y oportunidades |
| Stock API | Consulta de inventario |
| Pagos API | Procesamiento de pagos |
| Gateway externo | Integración externa |
| PostgreSQL | Base de datos |
| HAProxy | Balanceo y acceso a servicios |
| Node Exporter | Métricas del host |
| PostgreSQL Exporter | Métricas de la base de datos |

Los servicios fueron desplegados utilizando Docker Compose.

Se verificó que los contenedores principales estuvieran operativos y que las plataformas respondieran correctamente a sus respectivos endpoints de salud.

### Instancia 2: andys-monitoreo

**Tipo:** EC2 t3.small  
**Sistema operativo:** Amazon Linux 2023  
**Almacenamiento:** 20 GB gp3  
**Función:** infraestructura centralizada de monitoreo.

Componentes desplegados:

- Prometheus.
- Grafana.
- Node Exporter.

Esta separación permite mantener las herramientas de monitoreo independientes de las aplicaciones supervisadas.

### Arquitectura lógica

```text
                  USUARIOS
                     |
                     v
              +-------------+
              |   HAProxy   |
              +-------------+
                     |
                     v
        +--------------------------+
        |       ANDYS-APP          |
        |       EC2 t3.medium      |
        |                          |
        |  Web / Agenda / CRM      |
        |  Stock / Pagos / Gateway |
        |  PostgreSQL              |
        |  Node Exporter           |
        |  PostgreSQL Exporter     |
        +--------------------------+
                     |
                     | Métricas
                     v
        +--------------------------+
        |    ANDYS-MONITOREO       |
        |       EC2 t3.small       |
        |                          |
        |       Prometheus         |
        |         Grafana          |
        |       Node Exporter      |
        +--------------------------+
                     |
             +-------+-------+
             |               |
             v               v
          Dashboards      Consultas
           Grafana        PromQL

        AWS CLOUDWATCH
               |
       +-------+-------+
       |               |
       v               v
   CloudWatch Logs   Metric Filters
       |               |
       +-------+-------+
               |
               v
          CloudWatch
            Alarms
               |
               v
             Amazon
              SNS
               |
               v
          Notificación
             Email
```

## 4.2 Configuración de seguridad y conectividad

Se configuraron dos Security Groups:

- `andys-app-sg`: controla el acceso a la instancia de aplicación.
- `andys-monitoreo-sg`: controla el acceso a la instancia de monitoreo.

Se habilitaron los puertos necesarios para:

| Puerto | Servicio |
|---|---|
| 22 | SSH |
| 80 | Acceso web |
| 3000 | Grafana |
| 9090 | Prometheus |
| 8404 | Estadísticas HAProxy |
| 8081–8086 | Plataformas de Andys Motors |
| 9100 | Node Exporter |
| 9187 | PostgreSQL Exporter |

Se configuraron reglas de acceso para permitir la comunicación entre las instancias y restringir el acceso a los servicios de monitoreo según las necesidades del laboratorio.

## 4.3 Despliegue de las aplicaciones con Docker

Se instaló Docker y Docker Compose en las instancias EC2.

Se clonó el repositorio del proyecto y se configuraron los archivos de entorno necesarios para ejecutar los servicios.

Los archivos `.env` contienen parámetros de configuración y credenciales, por lo que se mantuvieron protegidos y excluidos del repositorio mediante `.gitignore`.

Se configuraron los contenedores de aplicación y exporters.

**Resultado de validación:**

- Las seis plataformas principales respondieron correctamente.
- PostgreSQL presentó estado saludable.
- HAProxy se mantuvo operativo.
- Node Exporter y PostgreSQL Exporter estuvieron disponibles.
- Los endpoints de salud devolvieron HTTP 200.

## 4.4 Prometheus y recopilación de métricas

Se instaló Prometheus en la instancia `andys-monitoreo`.

Se configuraron los objetivos de recopilación en `monitoreo/prometheus/prometheus.yml`.

La configuración permite obtener métricas de:

- Las seis plataformas.
- HAProxy.
- Node Exporter de la instancia de aplicación.
- PostgreSQL Exporter.
- Node Exporter de monitoreo.
- Prometheus.

**Resultado de validación:** 11 objetivos de recopilación se encontraron en estado `UP`.

Se comprobó que Prometheus estuviera saludable y que los objetivos respondieran correctamente.

La configuración permite consultar métricas relacionadas con:

- Solicitudes HTTP.
- Códigos de estado.
- Latencia de solicitudes.
- CPU.
- Memoria.
- Almacenamiento.
- Conexiones y transacciones de PostgreSQL.
- Actividad de HAProxy.

## 4.5 Análisis mediante consultas PromQL

Se ejecutaron consultas PromQL para analizar el comportamiento de las plataformas.

### Disponibilidad de los objetivos

```promql
min(up)
```

Resultado: `1`.

Esto indica que todos los objetivos estaban disponibles durante la consulta.

### Solicitudes HTTP acumuladas por servicio

```promql
sum by (servicio) (http_requests_total)
```

En una de las validaciones se obtuvo un total acumulado de **90.819 solicitudes HTTP**.

### Solicitudes por segundo

```promql
sum by (servicio) (
  rate(http_requests_total[5m])
)
```

Permitió analizar el volumen de solicitudes recientes por plataforma.

### Porcentaje de errores HTTP 5xx

```promql
sum by (servicio) (
  rate(http_requests_total{status_code=~"5.."}[5m])
)
```

Se utilizó para identificar errores del servidor durante la ventana de análisis.

### Latencia promedio

```promql
sum by (servicio) (
  rate(http_request_duration_seconds_sum[5m])
)
/
sum by (servicio) (
  rate(http_request_duration_seconds_count[5m])
)
```

### Latencia p95

```promql
histogram_quantile(
  0.95,
  sum by (le) (
    rate(http_request_duration_seconds_bucket[5m])
  )
)
```

El percentil 95 observado fue aproximadamente 4,75 ms en la ventana consultada.

Este resultado corresponde a las métricas recopiladas durante las pruebas realizadas y no representa una garantía de latencia bajo cualquier carga.

### Uso de CPU

```promql
100 - (
  avg by (instance) (
    rate(node_cpu_seconds_total{mode="idle"}[5m])
  ) * 100
)
```

### Memoria utilizada

```promql
100 * (
  1 -
  node_memory_MemAvailable_bytes
  /
  node_memory_MemTotal_bytes
)
```

### Estado de PostgreSQL

```promql
pg_up
```

Resultado: `1`.

La base de datos se encontraba disponible durante la validación.

### Conexiones activas

```promql
pg_stat_database_numbackends
```

Se verificaron las conexiones activas de la base de datos.

## 4.6 Dashboards de Grafana

Se implementaron tres dashboards mediante archivos JSON y aprovisionamiento automático desde la configuración de Grafana.

### Dashboard 1: Andys Motors - Aplicaciones y tráfico HTTP

**Objetivo:** supervisar el comportamiento de las plataformas.

Paneles implementados:

- Solicitudes por segundo por servicio.
- Solicitudes HTTP acumuladas.
- Porcentaje de errores 5xx.
- Latencia p95.
- Tasas de respuestas 4xx y 5xx.
- Cantidad de objetivos disponibles.

### Dashboard 2: Andys Motors - Infraestructura

**Objetivo:** supervisar los recursos de las instancias EC2.

Paneles implementados:

- Uso de CPU.
- Porcentaje de memoria utilizada.
- Memoria disponible.
- Porcentaje de disco utilizado.
- Espacio disponible en disco.
- Estado de los exporters.

### Dashboard 3: Andys Motors - PostgreSQL y HAProxy

**Objetivo:** supervisar la base de datos y el balanceador.

Paneles implementados:

- Estado de PostgreSQL.
- Conexiones activas.
- Transacciones por segundo.
- Porcentaje de aciertos de caché.
- Bloqueos de base de datos.
- Sesiones de HAProxy.
- Solicitudes por segundo de HAProxy.

Los tres dashboards fueron consultados desde Grafana y se comprobó que presentaran información de las métricas recopiladas por Prometheus.

## 4.7 AWS CloudWatch: centralización de logs

Se configuró Docker para utilizar el controlador de logs `awslogs`.

Los contenedores envían sus registros a AWS CloudWatch Logs mediante el grupo:

`/andysmotors/app`

Se configuró una retención de 7 días.

También se verificó la creación de streams correspondientes a los distintos servicios.

### Filtros métricos implementados

Se crearon cinco filtros métricos:

| Filtro | Métrica generada | Namespace |
|---|---|---|
| agenda-descartados | AgendamientosDescartados | AndysMotors/Negocio |
| agenda-respondidos-201 | AgendamientosRespondidos201 | AndysMotors/Negocio |
| crm-oportunidades-huerfanas | OportunidadesHuerfanas | AndysMotors/Negocio |
| plataformas-5xx | Errores5xx | AndysMotors/Tecnico |
| pagos-latencia-ms | LatenciaPagosMs | AndysMotors/Tecnico |

Estos filtros permiten transformar eventos de los logs en métricas que pueden utilizarse en alarmas y dashboards.

## 4.8 CloudWatch Alarms y Amazon SNS

Se configuró el tópico SNS:

`andys-soporte-alertas`

Se registró y confirmó una suscripción de correo electrónico para recibir notificaciones.

Se implementaron tres alarmas:

| Alarma | Condición |
|---|---|
| AndysMotors-Agenda-AgendamientosDescartados | Agendamientos descartados mayor o igual a 1 |
| AndysMotors-Plataformas-Errores5xx | Cinco o más errores 5xx |
| AndysMotors-Pagos-LatenciaAlta | Latencia promedio superior a 2000 ms |

Las alarmas fueron configuradas para enviar notificaciones mediante Amazon SNS.

Se realizaron pruebas controladas de publicación SNS y cambio de estado de alarma.

**Resultado de validación:**

- El tópico SNS recibió publicaciones de prueba.
- La suscripción de correo fue confirmada.
- Las alarmas tenían configuradas sus acciones SNS.
- Se ejecutó una prueba controlada de estado `ALARM`.
- Se verificó la recepción de los correos de notificación.
- Posteriormente se restauró el estado de la alarma a `OK`.

## 4.9 Dashboard centralizado de CloudWatch

Se creó el dashboard:

`AndysMotors-Observabilidad`

Se configuró mediante el archivo:

`cloudwatch/dashboard.json`

El dashboard permite centralizar la visualización de métricas relacionadas con la infraestructura y la operación del sistema.

Se verificó su creación mediante AWS CLI y se publicó la configuración en el repositorio GitHub.

## 4.10 FinOps y etiquetado de recursos

Se realizó un inventario de los recursos utilizados en el proyecto:

- Dos instancias EC2.
- Dos volúmenes EBS.
- Dos Security Groups.
- Un grupo de logs CloudWatch.
- Un tópico SNS.
- Tres alarmas CloudWatch.
- Un dashboard CloudWatch.

Se aplicaron etiquetas para facilitar la identificación y clasificación de los recursos.

Entre las etiquetas utilizadas se encuentran:

| Clave | Valor |
|---|---|
| Proyecto | AndysMotors |
| Curso | ADY1103 |
| Ambiente | lab |
| Responsable | CHACON |
| Fase | FinOps |
| Componente | Según recurso |
| CentroCosto | Según componente |

Se documentaron estimaciones de costos en:

`finops/costos.md`

La estimación de referencia incluye:

| Recurso | Estimación mensual |
|---|---:|
| EC2 andys-monitoreo t3.small | USD 15,18 |
| EBS gp3 de monitoreo | USD 1,60 |
| CloudWatch Logs almacenamiento | Aproximadamente USD 0,10 |
| Métricas personalizadas | USD 1,50 |
| Alarmas estándar | USD 0,30 |
| Dashboard CloudWatch | USD 0,00 |
| SNS email | USD 0,00 |
| **Total estimado** | **USD 18,68 + ingesta de logs** |

Esta estimación corresponde a los supuestos documentados para el entorno de observabilidad y no representa el costo total real de las dos instancias ni una factura final de AWS.

Se consultó AWS Cost Explorer. Los resultados disponibles presentaron ajustes negativos de valores extremadamente pequeños y no permitieron establecer un costo real verificable de EC2 y EBS.

Por este motivo, no se utilizaron esos resultados como una medición definitiva del gasto.

Los parámetros económicos del postmortem y el costo horario en CLP quedaron pendientes de validación con los datos oficiales correspondientes.

# 5. Resultados generales

Durante las fases completadas se obtuvieron los siguientes resultados:

| Elemento | Resultado |
|---|---|
| Instancias EC2 | 2 desplegadas |
| Plataformas principales | 6 operativas |
| PostgreSQL | Saludable |
| HAProxy | Operativo |
| Exporters | Operativos |
| Objetivos Prometheus | 11 UP |
| Solicitudes HTTP acumuladas | 90.819 en una validación |
| Errores HTTP 5xx históricos | 32 en una consulta acumulada |
| Estado de PostgreSQL | `pg_up = 1` |
| Dashboards Grafana | 3 implementados |
| Dashboard CloudWatch | 1 implementado |
| Filtros métricos | 5 implementados |
| Alarmas CloudWatch | 3 implementadas |
| Tópico SNS | Configurado |
| Suscripción SNS | Confirmada |
| Prueba de notificación | Correo recibido |
| Etiquetado FinOps | Aplicado a los recursos revisados |

Los valores de métricas corresponden a las consultas realizadas durante las pruebas y pueden variar con el tiempo y el tráfico generado.

# 6. Estado de las fases del proyecto

| Fase | Actividad | Estado |
|---|---|---|
| 0 | Preparación del repositorio y entorno | Completada |
| 1 | Configuración de Security Groups | Completada |
| 2 | Despliegue de la aplicación y servicios | Completada |
| 3 | Implementación de Prometheus y Grafana | Completada |
| 4 | Generación de tráfico y validación inicial | Completada |
| 5 | Consultas y análisis PromQL | Completada |
| 6 | Implementación de dashboards Grafana | Completada |
| 7 | CloudWatch, alarmas y SNS | Completada |
| 8 | FinOps y etiquetado de recursos | Actividades técnicas completadas; parámetros económicos pendientes de validación |
| 9 | Simulación de incidentes y evidencias | Pendiente |
| 10 | Entrega de evidencias y limpieza final | Pendiente |

**Importante:** La fase 9 no fue ejecutada. Por lo tanto, no se presentan resultados de simulaciones de incidentes, tiempos MTTD medidos, correos de alarmas provocadas por incidentes ni grabaciones GIF como si hubieran sido obtenidos.

# 7. Conclusiones

La implementación permitió construir una infraestructura de observabilidad funcional para Andys Motors, integrando herramientas de código abierto y servicios administrados de AWS.

La separación entre aplicación y monitoreo mediante dos instancias EC2 permitió organizar los componentes y mantener una plataforma centralizada para la recopilación y visualización de métricas.

Prometheus permitió recopilar información de once objetivos, mientras que Grafana facilitó el análisis mediante tres dashboards especializados.

La integración con CloudWatch permitió centralizar los logs de los contenedores y transformar eventos en métricas personalizadas. A su vez, las alarmas y Amazon SNS demostraron la capacidad de generar notificaciones automáticas mediante pruebas controladas.

Finalmente, la implementación de etiquetas FinOps permitió mejorar la identificación y clasificación de los recursos desplegados.

Aunque las fases de implementación, monitoreo, visualización, alertamiento y etiquetado fueron desarrolladas y validadas, todavía quedan pendientes la simulación de incidentes, la documentación de sus evidencias y la validación de los parámetros económicos oficiales.

El proyecto constituye una base funcional de observabilidad para Andys Motors y permite continuar con las pruebas de resiliencia y evaluación de incidentes en etapas posteriores.

# 8. Referencias

- Amazon Web Services. AWS Documentation: Amazon EC2. https://docs.aws.amazon.com/ec2/
- Amazon Web Services. AWS Documentation: Amazon CloudWatch. https://docs.aws.amazon.com/cloudwatch/
- Amazon Web Services. AWS Documentation: Amazon SNS. https://docs.aws.amazon.com/sns/
- Amazon Web Services. AWS Pricing Calculator. https://calculator.aws/
- Grafana Labs. Grafana Documentation. https://grafana.com/docs/grafana/latest/
- Prometheus Authors. Prometheus Documentation. https://prometheus.io/docs/
- Docker. Docker Documentation. https://docs.docker.com/
- PostgreSQL Global Development Group. PostgreSQL Documentation. https://www.postgresql.org/docs/
- FinOps Foundation. FinOps Framework. https://www.finops.org/framework/

---

**Proyecto:** Andys Motors — Monitoreo y Observabilidad  
**Asignatura:** ADY1103  
**Repositorio:** andys-motors-observabilidad  
**Responsable:** CHACON
