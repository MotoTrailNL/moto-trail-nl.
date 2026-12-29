# Conectar registro de pilotos y administrador (v0.7)

Esta versión agrega registro e inicio de sesión con Supabase y un panel de eventos. Para que funcione en la web publicada, hay que conectar un proyecto Supabase. El repositorio incluye `supabase-setup.sql`.

## 1. Crear el proyecto
1. Entra a https://supabase.com/ y crea una cuenta/proyecto en el plan gratuito disponible.
2. Anota la contraseña de base de datos en un lugar seguro; no la pongas en el código.
3. En el proyecto, abre **Project Settings > API** (o **Data API / API Keys**, según la interfaz).
4. Copia el **Project URL** y la clave pública **anon / publishable**. Nunca uses `service_role` ni una clave secreta en el navegador.

## 2. Crear tablas y permisos
1. Abre **SQL Editor > New query**.
2. Copia todo el contenido de `supabase-setup.sql` y ejecútalo.
3. Debe terminar sin errores.

## 3. Conectar el sitio
1. Abre `config.js` en el repositorio de GitHub.
2. Pulsa el lápiz para editarlo.
3. Sustituye `PEGA_AQUI_TU_SUPABASE_PROJECT_URL` por tu Project URL entre comillas.
4. Sustituye `PEGA_AQUI_TU_SUPABASE_ANON_PUBLIC_KEY` por la clave anon/publishable entre comillas.
5. Guarda con **Commit changes**. Estas dos claves públicas están diseñadas para uso en navegador; la seguridad la aplican las políticas RLS de la base de datos.

## 4. Crear la cuenta piloto que será administradora
1. Espera a que GitHub Pages publique el cambio.
2. Abre la app, entra a **Perfil** y crea una cuenta con el correo que será la cuenta maestra.
3. Confirma el correo si Supabase te lo solicita e inicia sesión.
4. En Supabase abre **SQL Editor > New query** y ejecuta este bloque, reemplazando el correo por el correo exacto usado en el registro:

```sql
begin;
-- Solo asigna admin si todavía no existe otro administrador.
update public.user_roles
set role = 'admin'
where user_id = (select id from auth.users where lower(email) = lower('TU_CORREO_ADMIN@EJEMPLO.COM'))
  and not exists (select 1 from public.user_roles where role = 'admin');
commit;
```

5. Cierra sesión y vuelve a entrar en la app. En Perfil aparecerá **ADMINISTRADOR** y el acceso al Panel de administración.
6. Si el bloque no modifica una fila, verifica que el correo ya esté confirmado y que no exista otro administrador. El índice de base de datos permite un solo administrador general.

## 5. Publicar eventos
En **Perfil > Panel de administración**, completa el formulario y pulsa **Publicar evento**. Los eventos publicados aparecerán en **Comunidad / Eventos** para todos los visitantes. Solo la cuenta con rol `admin` puede crear, editar o eliminar eventos; en esta primera entrega el panel permite crear y eliminar.

## Seguridad y alcance
- Los registros nuevos reciben automáticamente rol `pilot`; nadie puede elegir `admin` en el formulario.
- La autorización se verifica en Supabase mediante Row Level Security, no solo ocultando botones.
- La clave `service_role` jamás debe ponerse en `config.js` ni en GitHub.
- El enlace de cartel se introduce como URL; la carga de imágenes directamente a Supabase Storage queda para una siguiente iteración.
- Esta versión no implementa inscripciones, pagos, notificaciones ni edición de eventos; el panel inicial crea y elimina eventos.
- El plan gratuito de Supabase tiene límites y condiciones que pueden cambiar; revisa el panel de uso del proyecto.
