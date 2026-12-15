-- DARK MUSCLE EXERCISE INTELLIGENCE — Supabase schema (PostgreSQL + RLS)
-- Estado: PREPARADO, no ejecutado. Ejecutar en el SQL Editor del proyecto Supabase
-- de Alexey (cuenta suya) y verificar con una cuenta de prueba antes de producción.
-- Nunca pegar la service_role key en el frontend ni en el chat.

create extension if not exists "pgcrypto";

-- ============ CATÁLOGO PÚBLICO ============
create table if not exists public.muscle_groups (
  id text primary key,               -- pecho, espalda, hombros, biceps, triceps,
                                     -- antebrazos, cuadriceps, isquiotibiales,
                                     -- gluteos, gemelos, abdominales
  name_es text not null,
  name_en text,
  anatomy_es text,
  created_at timestamptz not null default now()
);

create table if not exists public.muscles (
  id text primary key,               -- pectoral_mayor, dorsal_ancho, deltoides_medio...
  group_id text not null references public.muscle_groups(id),
  name_es text not null,
  name_en text,
  function_es text,
  view text not null default 'anterior' check (view in ('anterior','posterior','ambas'))
);

create table if not exists public.exercises (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  name_es text not null,
  name_en text,
  group_id text not null references public.muscle_groups(id),
  primary_muscle_id text references public.muscles(id),
  equipment text not null check (equipment in ('maquina','mancuernas','barra','polea','peso_corporal','bandas')),
  level text not null check (level in ('principiante','intermedio','avanzado')),
  movement_type text not null,       -- empuje, tiron, flexion, extension, aislamiento, compuesto
  start_position text not null,
  steps jsonb not null default '[]', -- ["paso 1", ...]
  concentric text not null,
  eccentric text not null,
  breathing text not null,
  common_errors jsonb not null default '[]',
  technical_tips jsonb not null default '[]',
  advantages text,
  limitations text,
  safety text,
  trajectory text,                   -- para el comparador
  stability_required smallint check (stability_required between 1 and 5),
  freedom_of_movement smallint check (freedom_of_movement between 1 and 5),
  technical_difficulty smallint check (technical_difficulty between 1 and 5),
  media_url text,                    -- vídeo/animación verificada del propio ejercicio
  status text not null default 'published' check (status in ('draft','published','archived')),
  is_pro boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.exercise_muscles (
  exercise_id uuid not null references public.exercises(id) on delete cascade,
  muscle_id text not null references public.muscles(id),
  role text not null check (role in ('primary','secondary')),
  primary key (exercise_id, muscle_id)
);

create table if not exists public.exercise_relations (
  exercise_id uuid not null references public.exercises(id) on delete cascade,
  related_id uuid not null references public.exercises(id) on delete cascade,
  relation text not null check (relation in ('variant','alternative')),
  primary key (exercise_id, related_id, relation)
);

create table if not exists public.scientific_references (
  id uuid primary key default gen_random_uuid(),
  exercise_id uuid references public.exercises(id) on delete cascade,
  citation text not null,            -- solo referencias reales y verificadas
  url text,
  note text
);

create table if not exists public.articles (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  category text not null,            -- anatomia, biomecanica, tecnica, hipertrofia, fuerza, errores, comparaciones, evidencia
  title_es text not null,
  meta_description text,
  body_es text not null,
  status text not null default 'published' check (status in ('draft','published','archived')),
  created_at timestamptz not null default now()
);

-- ============ USUARIOS ============
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique,
  display_name text,
  is_public boolean not null default false,
  is_pro boolean not null default false,
  xp integer not null default 0,
  role text not null default 'user' check (role in ('user','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.favorites (
  user_id uuid not null references auth.users(id) on delete cascade,
  exercise_id uuid not null references public.exercises(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, exercise_id)
);

create table if not exists public.collections (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  is_public boolean not null default false,
  share_token text unique not null default encode(gen_random_bytes(12), 'hex'),
  created_at timestamptz not null default now()
);

create table if not exists public.collection_exercises (
  collection_id uuid not null references public.collections(id) on delete cascade,
  exercise_id uuid not null references public.exercises(id) on delete cascade,
  position integer not null default 0,
  primary key (collection_id, exercise_id)
);

create table if not exists public.workouts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  is_public boolean not null default false,
  share_token text unique not null default encode(gen_random_bytes(12), 'hex'),
  created_at timestamptz not null default now()
);

create table if not exists public.workout_exercises (
  workout_id uuid not null references public.workouts(id) on delete cascade,
  exercise_id uuid not null references public.exercises(id) on delete cascade,
  position integer not null default 0,
  sets integer not null default 3,
  reps text not null default '8-12',
  rest_seconds integer not null default 90,
  primary key (workout_id, exercise_id)
);

create table if not exists public.view_history (
  user_id uuid not null references auth.users(id) on delete cascade,
  exercise_id uuid not null references public.exercises(id) on delete cascade,
  viewed_at timestamptz not null default now(),
  primary key (user_id, exercise_id)
);

create table if not exists public.quiz_results (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  score integer not null,
  total integer not null,
  xp_earned integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.user_badges (
  user_id uuid not null references auth.users(id) on delete cascade,
  badge_id text not null,            -- experto_pecho, maestro_biomecanica, especialista_espalda, anatomia_avanzada
  earned_at timestamptz not null default now(),
  primary key (user_id, badge_id)
);

-- ============ RLS ============
alter table public.muscle_groups enable row level security;
alter table public.muscles enable row level security;
alter table public.exercises enable row level security;
alter table public.exercise_muscles enable row level security;
alter table public.exercise_relations enable row level security;
alter table public.scientific_references enable row level security;
alter table public.articles enable row level security;
alter table public.profiles enable row level security;
alter table public.favorites enable row level security;
alter table public.collections enable row level security;
alter table public.collection_exercises enable row level security;
alter table public.workouts enable row level security;
alter table public.workout_exercises enable row level security;
alter table public.view_history enable row level security;
alter table public.quiz_results enable row level security;
alter table public.user_badges enable row level security;

-- Lectura pública del catálogo publicado
create policy "catalogo publico" on public.muscle_groups for select using (true);
create policy "musculos publicos" on public.muscles for select using (true);
create policy "ejercicios publicados" on public.exercises for select using (status = 'published');
create policy "ejercicio-musculos publicos" on public.exercise_muscles for select using (true);
create policy "relaciones publicas" on public.exercise_relations for select using (true);
create policy "referencias publicas" on public.scientific_references for select using (true);
create policy "articulos publicados" on public.articles for select using (status = 'published');

-- Escritura del catálogo solo admin
create policy "admin escribe ejercicios" on public.exercises for all
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'))
  with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));
create policy "admin escribe articulos" on public.articles for all
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'))
  with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));

-- Datos propios del usuario
create policy "perfil propio o publico" on public.profiles for select using (id = auth.uid() or is_public);
create policy "editar perfil propio" on public.profiles for update using (id = auth.uid()) with check (id = auth.uid());
create policy "crear perfil propio" on public.profiles for insert with check (id = auth.uid());

create policy "favoritos propios" on public.favorites for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "historial propio" on public.view_history for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "quiz propio" on public.quiz_results for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "insignias propias" on public.user_badges for all using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "colecciones propias o publicas" on public.collections for select using (user_id = auth.uid() or is_public);
create policy "gestionar colecciones propias" on public.collections for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "items de coleccion visibles" on public.collection_exercises for select
  using (exists (select 1 from public.collections c where c.id = collection_id and (c.user_id = auth.uid() or c.is_public)));
create policy "gestionar items propios" on public.collection_exercises for all
  using (exists (select 1 from public.collections c where c.id = collection_id and c.user_id = auth.uid()))
  with check (exists (select 1 from public.collections c where c.id = collection_id and c.user_id = auth.uid()));

create policy "workouts propios o publicos" on public.workouts for select using (user_id = auth.uid() or is_public);
create policy "gestionar workouts propios" on public.workouts for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "items workout visibles" on public.workout_exercises for select
  using (exists (select 1 from public.workouts w where w.id = workout_id and (w.user_id = auth.uid() or w.is_public)));
create policy "gestionar items workout propios" on public.workout_exercises for all
  using (exists (select 1 from public.workouts w where w.id = workout_id and w.user_id = auth.uid()))
  with check (exists (select 1 from public.workouts w where w.id = workout_id and w.user_id = auth.uid()));
