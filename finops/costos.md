# Costos del entorno de observabilidad (us-east-1, precios de lista: verificar en AWS Pricing Calculator)

| Recurso | Supuesto | USD/mes |
|---|---|---|
| EC2 andys-monitoreo t3.small | 730 h x 0,0208 | 15,18 |
| EBS gp3 monitoreo | 20 GB x 0,08 | 1,60 |
| CloudWatch Logs ingesta | X GB/mes x 0,50 (medir en el log group) | ? |
| CloudWatch Logs almacenamiento | retencion 7 dias | ~0,10 |
| Metricas personalizadas | 5 x 0,30 | 1,50 |
| Alarmas estandar | 3 x 0,10 | 0,30 |
| Dashboard CloudWatch | 1 (3 primeros gratis) | 0,00 |
| SNS email | primeras 1.000 gratis | 0,00 |
| **Total** | | **~19 + logs** |

Costo/hora en CLP = Total USD / 730 x tipo de cambio  -> poner en andys:param_costo_observabilidad_clp_hora
