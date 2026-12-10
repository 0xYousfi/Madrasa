-- Banque de questions des Explorateurs : les tiroirs et les règles (étape 2, validée le 10 décembre 2026).
-- Voir docs/conception/banque/. Appliqué par .github/workflows/banque.yml, une seule fois.
-- L'appli des enfants ne lit jamais cette base : elle reçoit un paquet des seules questions validées.

create extension if not exists pg_trgm with schema extensions;

-- ---------------------------------------------------------------- Personnes
create table public.personnes (
  user_id   uuid primary key references auth.users (id) on delete cascade,
  nom       text not null,
  role      text not null check (role in ('administrateur', 'relecteur')),
  cree_le   timestamptz not null default now()
);
comment on table public.personnes is 'Un compte par personne. administrateur : valide, corrige, refuse, publie. relecteur : donne son avis, signale.';

-- ---------------------------------------------------------------- Leçons
create table public.lecons (
  id        text primary key,               -- l'identifiant de l'appli (ex. sira-hijra)
  titre     text not null,
  univers   text not null,
  niveau    int  not null check (niveau between 1 and 20),
  ordre     int  not null default 0,        -- place sur le chemin
  maj_le    timestamptz not null default now()
);
comment on table public.lecons is 'Recopiée depuis les fichiers de l''appli (assets/lessons, assets/path.json).';

-- ---------------------------------------------------------------- Faits sourcés
create table public.faits (
  id          text primary key,             -- fait-<univers>-<sujet>-<n>
  lecon       text not null references public.lecons (id),
  enonce      text not null check (length(trim(enonce)) > 0),
  source_type text not null check (source_type in ('coran', 'hadith', 'sira', 'tafsir', 'lecon', 'arabe')),
  reference   text not null check (length(trim(reference)) > 0),   -- ex. « Sourate 9, verset 40 », « Sahih al-Bukhari 3653 »
  passage     text,                          -- le passage exact (traduction indiquée)
  ne_dit_pas  text,                          -- ce que la source ne dit pas : à ne jamais ajouter
  niveau_min  int  not null default 1 check (niveau_min between 1 and 20),
  sensible    boolean not null default false,
  statut      text not null default 'propose'
              check (statut in ('propose', 'verifie', 'valide_comite', 'a_verifier', 'refuse')),
  version     int  not null default 1,
  cree_par    text not null default 'agent',
  cree_le     timestamptz not null default now(),
  maj_le      timestamptz not null default now()
);

-- ---------------------------------------------------------------- Questions
create table public.questions (
  id          text primary key,              -- ne change jamais : la révision de l'enfant s'appuie dessus
  lecon       text not null references public.lecons (id),
  reserve     text not null check (reserve in ('lecon', 'revision', 'atelier')),
  atelier     text,                          -- pour la réserve atelier : a01-alif-ba…
  type        text not null check (type in (
                'qui', 'quoi', 'ou-quand', 'combien', 'parole', 'situation', 'vrai-faux', 'sens',
                'ecoute', 'lis', 'intrus', 'complete', 'associe', 'pourquoi', 'ordre', 'relie',
                'plusieurs', 'deux-biens', 'explique')),
  difficulte  int  not null check (difficulte between 1 and 4),
  enonce      text not null check (length(trim(enonce)) > 0),
  affiche     text,                          -- ce qu'on montre en grand (mot arabe…)
  vrai        boolean,                       -- vrai/faux seulement
  etapes      text[],                        -- ordre seulement : dans le bon ordre
  retour      text,                          -- l'explication (vrai/faux, ordre) ou le retour général
  fait_principal text references public.faits (id),
  cle         text generated always as (fait_principal || ':' || type) stored,
  statut      text not null default 'proposee'
              check (statut in ('proposee', 'verifiee', 'a_valider', 'validee', 'refusee', 'a_revoir')),
  proche_de   text references public.questions (id),   -- quasi-doublon détecté
  similarite  real,
  doublon_accepte boolean not null default false,       -- l'administrateur a jugé que ce n'est pas un doublon
  origine     text not null default 'agent' check (origine in ('agent', 'appli', 'humain')),
  version     int  not null default 1,
  cree_le     timestamptz not null default now(),
  maj_le      timestamptz not null default now(),
  check (reserve <> 'atelier' or atelier is not null),
  check (type <> 'vrai-faux' or vrai is not null),
  check (type <> 'ordre' or (etapes is not null and array_length(etapes, 1) between 3 and 5))
);

-- Les réponses d'une question à choix : 1 bonne, et 2 à 6 mauvaises (l'appli en tire 2 ou 3).
create table public.reponses (
  question  text not null references public.questions (id) on delete cascade,
  rang      int  not null,
  texte     text not null check (length(trim(texte)) > 0),
  correcte  boolean not null default false,
  retour    text not null check (length(trim(retour)) > 0),   -- jamais « Faux ! » : une piste
  primary key (question, rang)
);

-- Les faits qui justifient une question.
create table public.question_faits (
  question  text not null references public.questions (id) on delete cascade,
  fait      text not null references public.faits (id),
  primary key (question, fait)
);

-- Les avis des relecteurs (ils ne changent pas le statut).
create table public.avis (
  id        bigint generated always as identity primary key,
  question  text references public.questions (id) on delete cascade,
  fait      text references public.faits (id) on delete cascade,
  par       uuid references auth.users (id),
  texte     text not null,
  signalement boolean not null default false,
  le        timestamptz not null default now(),
  check ((question is null) <> (fait is null))
);

-- Qui a fait quoi, quand : écrit par la base elle-même.
create table public.historique (
  id        bigint generated always as identity primary key,
  objet     text not null check (objet in ('fait', 'question')),
  objet_id  text not null,
  action    text not null,
  avant     text,
  apres     text,
  par       uuid,
  le        timestamptz not null default now()
);

create index on public.faits (lecon);
create index on public.questions (lecon, reserve, statut);
create index on public.question_faits (fait);
create index on public.historique (objet, objet_id);
create index questions_enonce_trgm on public.questions using gin (enonce extensions.gin_trgm_ops);

-- ---------------------------------------------------------------- Règle 2 : une réserve ; une seule question « leçon » par leçon
create unique index une_question_par_lecon on public.questions (lecon)
  where reserve = 'lecon' and statut <> 'refusee';

-- ---------------------------------------------------------------- Règle 3 : jamais deux fois la même chose (fait + forme), toutes réserves confondues
create unique index cle_unique on public.questions (cle)
  where cle is not null and statut <> 'refusee';

-- ---------------------------------------------------------------- Outils
create or replace function public.normaliser(t text) returns text
language sql immutable as $$
  select trim(regexp_replace(
    translate(lower(coalesce(t, '')), 'àâäéèêëîïôöùûüç', 'aaaeeeeiioouuuc'),
    '[^a-z0-9\u0600-\u06ff]+', ' ', 'g'))
$$;

create or replace function public.est_membre() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.personnes where user_id = auth.uid())
$$;

create or replace function public.est_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.personnes where user_id = auth.uid() and role = 'administrateur')
$$;

-- ---------------------------------------------------------------- Règles 1 et 4, version et historique des questions
create or replace function public.question_avant() returns trigger
language plpgsql security definer set search_path = public, extensions as $$
declare
  voisin record;
  nb_bonnes int;
  nb_mauvaises int;
begin
  if tg_op = 'UPDATE' and (new.enonce, new.affiche, new.vrai, new.etapes, new.retour, new.type, new.difficulte, new.fait_principal)
      is distinct from (old.enonce, old.affiche, old.vrai, old.etapes, old.retour, old.type, old.difficulte, old.fait_principal) then
    new.version := old.version + 1;
    new.maj_le := now();
    -- Un texte changé repasse par la vérification (sauf si on le remet soi-même « à valider »).
    if old.statut = 'validee' and new.statut = 'validee' then new.statut := 'a_valider'; end if;
  end if;

  -- Règle 4 : quasi-doublon (formulation trop proche d'une autre question, toutes réserves).
  if tg_op = 'INSERT' or new.enonce is distinct from old.enonce then
    select q.id, extensions.similarity(public.normaliser(q.enonce), public.normaliser(new.enonce)) as s
      into voisin
      from public.questions q
     where q.id <> new.id and q.statut <> 'refusee'
       and public.normaliser(q.enonce) operator(extensions.%) public.normaliser(new.enonce)
       and coalesce(q.affiche, '') = coalesce(new.affiche, '')
     order by s desc limit 1;
    if found and voisin.s >= 0.6 then
      new.proche_de := voisin.id; new.similarite := voisin.s; new.doublon_accepte := false;
    else
      new.proche_de := null; new.similarite := null;
    end if;
  end if;

  -- Avant « à valider » ou « validée » : un fait, pas de doublon non tranché, des réponses complètes.
  if new.statut in ('a_valider', 'validee') and (tg_op = 'INSERT' or new.statut is distinct from old.statut) then
    if new.fait_principal is null then
      raise exception 'Règle 1 : la question % n''a pas de fait sourcé.', new.id;
    end if;
    if new.statut = 'validee' and exists (
        select 1 from public.question_faits qf join public.faits f on f.id = qf.fait
         where qf.question = new.id and f.statut in ('a_verifier', 'refuse')) then
      raise exception 'Règle 5 : un fait de la question % est à vérifier ou refusé.', new.id;
    end if;
    if new.proche_de is not null and not new.doublon_accepte then
      raise exception 'Règle 4 : la question % est trop proche de % (%). À trancher par l''administrateur.',
        new.id, new.proche_de, round(new.similarite::numeric, 2);
    end if;
    if new.type not in ('vrai-faux', 'ordre') and tg_op = 'UPDATE' then
      select count(*) filter (where correcte), count(*) filter (where not correcte)
        into nb_bonnes, nb_mauvaises from public.reponses where question = new.id;
      if nb_bonnes <> 1 or nb_mauvaises < 2 then
        raise exception 'La question % doit avoir 1 bonne réponse et au moins 2 mauvaises (% et %).',
          new.id, nb_bonnes, nb_mauvaises;
      end if;
    end if;
  end if;
  return new;
end $$;

create trigger question_avant before insert or update on public.questions
  for each row execute function public.question_avant();

-- Règle 1 : le fait principal fait partie des faits de la question.
create or replace function public.question_apres() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.fait_principal is not null then
    insert into public.question_faits (question, fait) values (new.id, new.fait_principal)
      on conflict do nothing;
  end if;
  if tg_op = 'INSERT' then
    insert into public.historique (objet, objet_id, action, apres, par)
      values ('question', new.id, 'creee', new.statut, auth.uid());
  elsif new.statut is distinct from old.statut then
    insert into public.historique (objet, objet_id, action, avant, apres, par)
      values ('question', new.id, 'statut', old.statut, new.statut, auth.uid());
  elsif new.version <> old.version then
    insert into public.historique (objet, objet_id, action, avant, apres, par)
      values ('question', new.id, 'texte', old.version::text, new.version::text, auth.uid());
  end if;
  return null;
end $$;

create trigger question_apres after insert or update on public.questions
  for each row execute function public.question_apres();

-- ---------------------------------------------------------------- Règle 5 : un fait corrigé renvoie ses questions « à revoir »
create or replace function public.fait_apres() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'UPDATE' and (
       (new.enonce, new.reference, new.passage, new.ne_dit_pas) is distinct from (old.enonce, old.reference, old.passage, old.ne_dit_pas)
       or (new.statut in ('a_verifier', 'refuse') and new.statut is distinct from old.statut)) then
    update public.faits set version = old.version + 1, maj_le = now() where id = new.id and version = old.version;
    update public.questions q set statut = 'a_revoir'
      where q.statut in ('a_valider', 'validee', 'verifiee')
        and exists (select 1 from public.question_faits qf where qf.question = q.id and qf.fait = new.id);
  end if;
  if tg_op = 'INSERT' then
    insert into public.historique (objet, objet_id, action, apres, par) values ('fait', new.id, 'cree', new.statut, auth.uid());
  elsif new.statut is distinct from old.statut then
    insert into public.historique (objet, objet_id, action, avant, apres, par) values ('fait', new.id, 'statut', old.statut, new.statut, auth.uid());
  end if;
  return null;
end $$;

create trigger fait_apres after insert or update on public.faits
  for each row execute function public.fait_apres();

-- ---------------------------------------------------------------- Sécurité : rien sans compte
alter table public.personnes      enable row level security;
alter table public.lecons         enable row level security;
alter table public.faits          enable row level security;
alter table public.questions      enable row level security;
alter table public.reponses       enable row level security;
alter table public.question_faits enable row level security;
alter table public.avis           enable row level security;
alter table public.historique     enable row level security;

revoke all on all tables in schema public from anon;
revoke all on all functions in schema public from anon;
grant select on all tables in schema public to authenticated;
grant insert, update on public.faits, public.questions, public.reponses, public.question_faits to authenticated;
grant delete on public.reponses, public.question_faits to authenticated;
grant insert on public.avis to authenticated;

create policy membres_lisent on public.personnes      for select to authenticated using (public.est_membre());
create policy membres_lisent on public.lecons         for select to authenticated using (public.est_membre());
create policy membres_lisent on public.faits          for select to authenticated using (public.est_membre());
create policy membres_lisent on public.questions      for select to authenticated using (public.est_membre());
create policy membres_lisent on public.reponses       for select to authenticated using (public.est_membre());
create policy membres_lisent on public.question_faits for select to authenticated using (public.est_membre());
create policy membres_lisent on public.avis           for select to authenticated using (public.est_membre());
create policy membres_lisent on public.historique     for select to authenticated using (public.est_membre());

create policy admin_ecrit on public.faits          for all to authenticated using (public.est_admin()) with check (public.est_admin());
create policy admin_ecrit on public.questions      for all to authenticated using (public.est_admin()) with check (public.est_admin());
create policy admin_ecrit on public.reponses       for all to authenticated using (public.est_admin()) with check (public.est_admin());
create policy admin_ecrit on public.question_faits for all to authenticated using (public.est_admin()) with check (public.est_admin());
create policy membres_donnent_avis on public.avis  for insert to authenticated
  with check (public.est_membre() and par = auth.uid());
