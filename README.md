# MediFlow-Infrastructure

Contenedores de Docker para dos API de citas médicas con .NET 10: [MediFlow.Clean](https://github.com/08edu02/MediFlow.Clean), con Clean Architecture, y [MediFlow.Layered](https://github.com/08edu02/MediFlow.Layered), con arquitectura en capas.

Es un proyecto breve del programa Arquitectura de Software en .NET 10, de Galaxy Training, hecho para demostrar lo aprendido.

## Servicios

| Servicio | Puerto local | Para qué se usa |
|---|---|---|
| SQL Server 2022 | 14330 | Base principal, `MediFlowCoreDb`: médicos, pacientes, citas y facturas |
| PostgreSQL 16 | 54330 | Base de informes, `MediFlowAnalyticsDb` |
| MongoDB 7 | 27018 | Auditoría, en `MediFlowAuditDb` |
| RabbitMQ 3 | 5672 | Eventos, en el exchange `mediflow.events` |
| MailHog | 1025 | Servidor SMTP de prueba |
| Seq | 5341 | Logs de las API |
| OpenTelemetry Collector | 4317 y 4318 | Recibe las trazas de las API |

## Cómo levantarlo

Necesitas Docker con Docker Compose.

```bash
git clone https://github.com/08edu02/MediFlow-Infrastructure.git
cd MediFlow-Infrastructure
docker compose up -d
```

La primera vez se crean solas las bases de datos, los datos de ejemplo y las colas. El contenedor `mediflow-sql-setup` se detiene al terminar su script: es lo esperado.

Las contraseñas del repositorio son valores de prueba para contenedores locales y están a propósito, para poder clonar y ejecutar sin configurar nada.

## Cómo probarlo

`docker compose ps` muestra los contenedores en marcha. Estos son los paneles:

| Panel | Dirección | Acceso |
|---|---|---|
| RabbitMQ | http://localhost:15672 | `RABBITMQ_DEFAULT_USER` y `RABBITMQ_DEFAULT_PASS`, en `.env` |
| Mongo Express | http://localhost:8082 | `admin` / `pass` |
| pgAdmin | http://localhost:5050 | `PGADMIN_MAIL` y `PGADMIN_PASS`, en `.env` |
| Seq | http://localhost:8081 | `admin` y `SEQ_ADMIN_PASSWORD`, en `.env` |
| MailHog | http://localhost:8025 | Sin contraseña |

El siguiente paso es levantar una de las dos API: las instrucciones están en su README.
