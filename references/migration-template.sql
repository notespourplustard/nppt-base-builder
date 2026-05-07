-- =============================================
-- BASE BUILDER — Migration initiale
-- =============================================
-- Ce SQL cree toutes les tables necessaires.
-- Les valeurs entre {{}} sont remplacees par les reponses de l'interview.

-- Fonction helper pour updated_at
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ── Settings du projet ──
CREATE TABLE public.app_settings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  cle text UNIQUE NOT NULL,
  valeur text,
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE public.app_settings ENABLE ROW LEVEL SECURITY;

CREATE TRIGGER app_settings_set_updated_at
  BEFORE UPDATE ON public.app_settings
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ── Profiles (lie a auth.users) ──
CREATE TABLE public.profiles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE UNIQUE NOT NULL,
  email text,
  nom text,
  avatar_url text,
  role text DEFAULT 'admin' CHECK (role IN ('admin', 'member')),
  theme text DEFAULT 'system' CHECK (theme IN ('light', 'dark', 'system')),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE TRIGGER profiles_set_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Trigger pour creer le profil automatiquement a l'inscription
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (user_id, email, role)
  VALUES (NEW.id, NEW.email, 'member');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- Fonction helper pour verifier le role admin
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.profiles
    WHERE user_id = auth.uid() AND role = 'admin'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER STABLE;

-- ── Onglets du tableau de bord ──
CREATE TABLE public.dashboard_tabs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  label text NOT NULL,
  slug text UNIQUE NOT NULL,
  icone text DEFAULT 'LayoutDashboard',
  ordre int DEFAULT 0,
  actif boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE public.dashboard_tabs ENABLE ROW LEVEL SECURITY;

CREATE TRIGGER dashboard_tabs_set_updated_at
  BEFORE UPDATE ON public.dashboard_tabs
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ── Agents IA ──
CREATE TABLE public.agents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  prenom text NOT NULL,
  fonction text NOT NULL,
  biographie text,
  avatar_url text,
  slug text UNIQUE NOT NULL,
  couleur_accent text DEFAULT '{{ACCENT_COLOR}}',
  actif boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE public.agents ENABLE ROW LEVEL SECURITY;

CREATE TRIGGER agents_set_updated_at
  BEFORE UPDATE ON public.agents
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ── Journal de bord (premier agent fonctionnel) ──
CREATE TABLE public.journal_entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  agent_id uuid REFERENCES public.agents(id) ON DELETE CASCADE,
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  contenu text NOT NULL,
  humeur text CHECK (humeur IN ('bien', 'neutre', 'difficile')),
  date_entry date DEFAULT CURRENT_DATE,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE public.journal_entries ENABLE ROW LEVEL SECURITY;

CREATE TRIGGER journal_entries_set_updated_at
  BEFORE UPDATE ON public.journal_entries
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ── Notifications ──
CREATE TABLE public.notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  titre text NOT NULL,
  message text,
  lu boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- ── Page views (analytics basique) ──
CREATE TABLE public.page_views (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  path text NOT NULL,
  referrer text,
  visitor_id text,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE public.page_views ENABLE ROW LEVEL SECURITY;

CREATE INDEX idx_page_views_created_at ON public.page_views (created_at DESC);

-- ══════════════════════════════════════════════════
-- RLS POLICIES — Audit complet
-- ══════════════════════════════════════════════════
--
-- Architecture :
--   - Page publique (vitrine) : visiteur non connecte (role anon)
--     → doit pouvoir lire le nom/description du projet (app_settings)
--     → doit pouvoir enregistrer une page vue (page_views)
--     → ne doit rien voir d'autre
--
--   - Admin (connecte via magic link) : role authenticated
--     → acces complet a tout
--
--   - Bucket avatars : PRIVE (pas public)
--     → seul l'admin connecte peut lire/ecrire ses fichiers
--

-- ── app_settings ──
-- Public : lecture seule (vitrine affiche le nom/description)
-- Admin : lecture + ecriture
CREATE POLICY "public_read_settings" ON public.app_settings
  FOR SELECT TO anon USING (true);
CREATE POLICY "admin_write_settings" ON public.app_settings
  FOR ALL TO authenticated USING (is_admin()) WITH CHECK (is_admin());

-- ── profiles ──
-- Admin : son propre profil uniquement
CREATE POLICY "own_profile" ON public.profiles
  FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- ── dashboard_tabs ──
-- Admin uniquement
CREATE POLICY "admin_all_tabs" ON public.dashboard_tabs
  FOR ALL TO authenticated USING (is_admin()) WITH CHECK (is_admin());

-- ── agents ──
-- Admin uniquement
CREATE POLICY "admin_all_agents" ON public.agents
  FOR ALL TO authenticated USING (is_admin()) WITH CHECK (is_admin());

-- ── journal_entries ──
-- Admin : ses propres entrees uniquement
CREATE POLICY "own_journal" ON public.journal_entries
  FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- ── notifications ──
-- Admin : ses propres notifications uniquement
CREATE POLICY "own_notifications" ON public.notifications
  FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- ── page_views ──
-- Public : insertion (tracking anonyme)
-- Admin : lecture (analytics)
CREATE POLICY "anon_track" ON public.page_views
  FOR INSERT TO anon WITH CHECK (true);
CREATE POLICY "authenticated_track" ON public.page_views
  FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "admin_read_views" ON public.page_views
  FOR SELECT TO authenticated USING (is_admin());

-- ══════════════════════════════════════════════════
-- STORAGE — Bucket avatars (PRIVE)
-- ══════════════════════════════════════════════════
--
-- Le bucket est cree via Supabase:execute_sql APRES la migration :
--   INSERT INTO storage.buckets (id, name, public)
--   VALUES ('avatars', 'avatars', false)
--   ON CONFLICT (id) DO NOTHING;
--
-- public = false → les URLs ne sont pas accessibles sans auth
-- L'admin utilise supabase.storage.from('avatars').createSignedUrl()
-- pour afficher son avatar, ou on passe par une API route /api/avatar
--

-- Upload : uniquement dans son propre dossier
CREATE POLICY "avatar_upload" ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

-- Lecture : uniquement ses propres fichiers
CREATE POLICY "avatar_read" ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

-- Mise a jour : uniquement ses propres fichiers
CREATE POLICY "avatar_update" ON storage.objects
  FOR UPDATE TO authenticated
  USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

-- Suppression : uniquement ses propres fichiers
CREATE POLICY "avatar_delete" ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

-- ── Donnees initiales ──
-- (inserees separement via Supabase:execute_sql avec les valeurs de l'interview)

-- ── Compte admin ──
-- IMPORTANT : desactiver d'abord le signup public dans
-- Authentication > Providers > Email > "Allow new users to sign up" = OFF
-- Puis creer le compte admin via l'API Supabase Auth (admin.createUser)
-- et UPDATE public.profiles SET role = 'admin' WHERE email = '[ADMIN_EMAIL]'
