# daemon.json (JSON no admite comentarios, por eso se explica aqui)

Se copia a `/etc/docker/daemon.json` en la EC2 andys-app.

| Clave | Para que |
|---|---|
| `log-driver: awslogs` | Docker envia el stdout de TODOS los contenedores a CloudWatch Logs, sin instalar agente |
| `awslogs-region` | Region del Learner Lab |
| `awslogs-group` | Log group creado antes (con tags y retencion de 7 dias) |
| `tag: {{.Name}}` | Un log stream por contenedor (andys-agenda-api, andys-crm-api...) |
| `mode: non-blocking` | Si CloudWatch no responde, la app NO se bloquea (prioriza disponibilidad) |

Los permisos los entrega el rol `LabRole` a traves de `LabInstanceProfile` (el Learner Lab no permite crear roles).
