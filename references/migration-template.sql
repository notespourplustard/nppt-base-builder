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
  INSERT INTO public.profiles (user_id, email)
  VALUES (NEW.id, NEW.email);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- ── Onglets du tableau de bord ──
CREATE TABLE public.dashboard_tabs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  label text NOT NULL,
  slug text UNIQUE NOT NULL,
  icone text DEFAULT 'LayoutDashboard',
  ordre int DEFAULT 0,
  actif boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE public.dashboard_tabs ENABLE ROW LEVEL SECURITY;

-- ── Agents IA ──
CREATE TABLE public.agents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  prenom text NOT NULL,
  fonction text NOT NULL,
  biographie text,
  avatar_url text,
  slug text UNIQUE NOT NULL,
  couleur_accent text DEFAULT '#6366f1',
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
  humeur text CHECK (humeur IN ('bien', 'neutre', 'difficile', null)),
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

-- ── RLS Policies ──
-- Profiles : l'utilisateur voit/modifie son profil
CREATE POLICY "users_own_profile" ON public.profiles
  FOR ALL USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Settings : tout utilisateur authentifie peut lire/ecrire
CREATE POLICY "authenticated_all" ON public.app_settings
  FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "authenticated_all" ON public.dashboard_tabs
  FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "authenticated_all" ON public.agents
  FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "own_journal" ON public.journal_entries
  FOR ALL USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "own_notifications" ON public.notifications
  FOR ALL USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Page views : insert public, read authenticated
CREATE POLICY "anon_insert" ON public.page_views
  FOR INSERT TO anon WITH CHECK (true);
CREATE POLICY "authenticated_read" ON public.page_views
  FOR SELECT TO authenticated USING (true);

-- ── Storage bucket pour les avatars ──
-- Cree le bucket "avatars" via Supabase:execute_sql :
--   INSERT INTO storage.buckets (id, name, public) VALUES ('avatars', 'avatars', true);
--
-- Puis les policies RLS sur storage.objects :

-- L'utilisateur peut uploader dans son propre dossier (prefixe = son user_id)
CREATE POLICY "avatar_upload" ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

-- L'utilisateur peut mettre a jour/supprimer ses propres fichiers
CREATE POLICY "avatar_update" ON storage.objects
  FOR UPDATE TO authenticated
  USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

CREATE POLICY "avatar_delete" ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

-- Lecture publique (le bucket est public, les avatars sont visibles par tous)
CREATE POLICY "avatar_public_read" ON storage.objects
  FOR SELECT TO anon, authenticated
  USING (bucket_id = 'avatars');

-- ── Donnees initiales ──
-- (inserees separement via Supabase:execute_sql avec les valeurs de l'interview)
