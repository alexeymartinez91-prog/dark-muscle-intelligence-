# DARK MUSCLE EXERCISE INTELLIGENCE — Configuración y despliegue

Estado: plataforma en construcción (versión pública funcional con cuentas y datos
persistidos en el navegador + capa Supabase preparada). Este documento separa lo
operativo de lo que necesita servicios externos. Nada de claves privadas por chat.

## 1. Arquitectura elegida y por qué

- **Frontend público estático** (HTML/CSS/JS, mobile-first): es la ruta que permite
  URL pública real, enlaces compartibles y publicación en GitHub Pages/Vercel sin
  coste, igual que el resto de apps DARK MUSCLE ya publicadas.
- **Persistencia inmediata**: cuentas, favoritos, colecciones, workouts, historial,
  XP e insignias se guardan en el navegador del usuario (localStorage). Funciona
  desde el primer día sin servidor, pero los datos viven en ese dispositivo.
- **Backend real preparado (Supabase)**: esquema PostgreSQL + RLS en
  `supabase-schema.sql`. Al conectar el proyecto Supabase de Alexey, la pantalla
  «Conexión Supabase» de la app acepta URL + clave pública (anon) y las cuentas
  pasan a ser reales entre dispositivos. La clave `service_role` jamás va en el
  frontend.
- **Stripe preparado, no activado**: página de precios y permisos PRO reales en la
  app; el cobro queda en «próximamente» hasta configurar productos y webhooks.

## 2. Activar Supabase (cuando Alexey quiera cuentas entre dispositivos)

1. Crear proyecto gratuito en supabase.com con su cuenta (región EU).
2. SQL Editor → pegar y ejecutar `supabase-schema.sql`.
3. Authentication → Email activado con confirmación; URL de redirección = URL pública.
4. Settings → API: copiar **Project URL** y **anon public key** (son públicas).
5. En la app: Admin/Ajustes → «Conexión Supabase» → pegar ambos valores → probar
   registro con una cuenta de prueba y verificar filas en `profiles`/`favorites`.
6. Dar rol admin a su cuenta: `update public.profiles set role='admin' where id='<su-uuid>';`
7. Migrar la biblioteca: importar los 150 ejercicios a `exercises` (JSON/CSV desde
   el panel admin) y comprobar conteos por grupo antes de anunciar el cambio.

## 3. Activar Stripe PRO (solo tras probar el flujo completo)

1. Cuenta Stripe a nombre de Alexey; crear producto «DARK MUSCLE PRO» (precio a
   decidir por Alexey; la app no fija precio real hasta que él lo apruebe).
2. Edge Function de checkout + webhook `checkout.session.completed` que marque
   `profiles.is_pro = true`; secreto del webhook solo en Supabase Secrets.
3. Probar en modo test con tarjeta 4242…: alta, cancelación y expiración.
4. Solo entonces cambiar el botón PRO de «próximamente» a checkout real.

## 4. Publicación

- **GitHub Pages (ruta actual del ecosistema DARK MUSCLE)**: repo público creado
  por Alexey el 2026-12-15 como `dark-muscle-intelligence-` (verificado en GitHub:
  existe, público y vacío; el nombre `dark-muscle-exercise-intelligence` no existe).
  Muse sube el HTML exportado y activa Pages (main, raíz). URL resultante si se
  publica con ese nombre:
  `https://alexeymartinez91-prog.github.io/dark-muscle-intelligence-/`.
  Si Alexey renombra el repo a `dark-muscle-exercise-intelligence` antes de
  publicar, la URL pasa a ser
  `https://alexeymartinez91-prog.github.io/dark-muscle-exercise-intelligence/`.
- **Vercel (cuando exista backend/SSR)**: importar el repo, variables
  `SUPABASE_URL` y `SUPABASE_ANON_KEY` como públicas; ninguna clave privada en el
  cliente. Dominio propio opcional para SEO serio.
- **SEO**: la versión estática lleva title/meta/OG/JSON-LD y rutas por ejercicio y
  grupo. Para indexación profunda por ejercicio en Google, la fase 2 es generar
  páginas estáticas por ejercicio (SSG) o SSR en Vercel; queda documentado, no
  simulado.

## 5. Anatomía 3D profesional (fase 2)

La v1 incluye anatomía interactiva real (anterior/posterior, zoom, músculos
clicables con ejercicios enlazados). Para el modelo 3D científico profesional:
licenciar un modelo GLTF anatómico (p. ej. bibliotecas 3D médicas con licencia
comercial), mapear cada malla a `muscles.id` del esquema y sustituir el visor
manteniendo la misma interfaz de selección. No usar modelos sin licencia verificada.

## 6. Vídeos/animaciones de ejercicios (fase 2)

Cada ficha tiene `media_url` preparado. Solo se publicará vídeo que corresponda
exactamente al ejercicio (grabación propia o animación IA revisada por Alexey);
nunca vídeos aleatorios como demostración de técnica.

## 7. Qué falta de Alexey antes del lanzamiento público

- Confirmar que el repo `dark-muscle-intelligence-` es el de este proyecto (o
  renombrarlo a `dark-muscle-exercise-intelligence`) y que está marcado en la
  selección de repositorios de la GitHub App de Muse.
- Decidir precio PRO y si se activa Supabase ahora o tras validar uso.
- Revisar las fichas de sus ejercicios más usados (su criterio de culturista).
- Datos legales/contacto para la página pública cuando se active PRO.
