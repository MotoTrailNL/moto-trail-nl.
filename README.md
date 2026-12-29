# Moto Trail Nuevo León — PWA v0.7

Aplicación web instalable con mapa MapLibre/OpenFreeMap, grabación GPS foreground, exportación GPX, registro e inicio de sesión de pilotos (Supabase), roles protegidos y panel de administración de eventos.

## Archivos
- `index.html`, `styles.css`, `app.js`: interfaz y funciones.
- `config.js`: URL y clave pública de Supabase (rellenar antes de publicar).
- `supabase-setup.sql`: tablas, trigger de alta de pilotos y políticas RLS.
- `CONFIGURACION-SUPABASE.md`: guía paso a paso para conectar backend y asignar la única cuenta maestra.
- `manifest.webmanifest`, `sw.js`, `assets/`: instalación PWA.

## Importante
El registro y los eventos no funcionarán hasta crear el proyecto Supabase, ejecutar el SQL y configurar `config.js`. El primer administrador se asigna manualmente desde SQL después de crear y confirmar esa cuenta piloto. Nunca publicar una clave `service_role`.

El mapa base necesita internet. El GPS debe mantenerse en primer plano; iOS puede suspender la ubicación con la app bloqueada. No se ofrecen mapas base offline en esta versión.

Para publicar, aloja los archivos en HTTPS (por ejemplo, GitHub Pages). La PWA cachea su shell, no los mapas ni datos privados.
