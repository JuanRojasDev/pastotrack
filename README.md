# Pasto App

Pasto App es una aplicacion Flutter para registrar lotes de pasto con foto,
funcionar sin conexion y sincronizar con el backend cuando vuelve internet.

## Reto original

Se tiene una necesidad de construir una aplicacion para capturar datos
relacionados con el pasto en una finca ganadera con cierta regularidad diaria.
Campos a capturar: numero del lote, hora de salida de animales y hora de
entrada en cada potrero. Dificultades tecnicas:

- No hay senal de internet; se debe sincronizar con base de datos remota.
- Los datos se capturan diariamente por una persona en campo.
- Se puede usar tableta, computador o celular.
- Los datos deben almacenarse en la nube.
- Solo captura, sin edicion de registros previos.

## Propuesta de solucion

Tecnologias recomendadas:

- App: Flutter (Android, iOS, Web).
- Cache offline: Hive (local).
- Backend: FastAPI + PostgreSQL.
- Almacenamiento de fotos: endpoint multipart + storage (firebase y local).
- Sincronizacion: push/pull con cursor.

Estrategia:

- Offline-first: guardar local si no hay internet.
- Sync: al volver conexion, subir pendientes y luego hacer pull.
- Inmutabilidad: sin edicion de registros; solo crear.
- Identificadores: UUID para evitar colisiones.

## Arquitectura (Clean Architecture)

La app sigue una estructura por capas:

- Domain: entidades y casos de uso (logica de negocio).
- Data: modelos, repositorios y datasources (local y remoto).
- Presentation: UI, bloc/cubit y paginas.

Separacion de responsabilidades:

- Entidad principal: PastoEntry.
- DataSource local (Hive) para cache offline.
- DataSource remoto (Dio) para API REST.
- Repository coordina offline/online y sincronizacion.
- Use cases exponen acciones simples a la UI.

## Flujo offline-first

1) Guardar:
	- Si hay internet, crea el entry en el backend y luego sube la foto.
	- Si no hay internet, guarda en cache local.

2) Sincronizar:
	- En pantalla de pendientes, el boton Sincronizar hace push de entries.
	- Despues de subir, elimina del cache local.
	- Luego hace pull para traer cambios del servidor.

3) Listas:
	- Registros pendientes: solo cache local.
	- Registros guardados: solo servidor.

## Subida de fotos (multipart)

Se evita base64 para no exceder limites de payload y timeouts.

Flujo:
- Crear entry sin foto.
- Subir imagen por multipart al endpoint de fotos.

## Manejo de conectividad

En Android se usa InternetConnectionChecker para detectar internet real.
En web se usa connectivity_plus para evitar requests externos.

## Construccion Android

Ejemplo release (arm64):

flutter build apk --release --target-platform android-arm64

## Documentacion del reto (resumen)

Problemas resueltos:

1) Sync y offline:
	- Cache local con Hive para entries sin conexion.
	- Sincronizacion push/pull al volver internet.

2) Inteligencia Artificial:
	- Integracion de Gemini IA para generar respuestas a prompts.
	- Control de habilitacion y manejo de estado en la UI.

3) Permisos de la aplicacion:
	- Solicitud de permisos de fotos/almacenamiento segun version de Android.
	- Manejo de rechazo de permisos antes de guardar en cache.

4) CORS y red:
	- CORS configurado en backend.
	- Base URL configurable por entorno.

5) UI:
	- Pagina de pendientes y pagina de guardados.
	- Preview modal al tocar la imagen.
