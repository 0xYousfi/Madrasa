-- Les questions posées au milieu des vidéos de récits (décisions des 21 et 28 décembre 2026).
-- La banque reste la seule source des questions : une pause renvoie à une question de la banque,
-- choisit 2 ou 3 de ses réponses (dans l'ordre affiché) et garde ce qui est propre à la vidéo :
-- l'énoncé court écrit sur l'image, la petite ligne de contexte, le texte dit par la voix, et un retour
-- par réponse (« Écoute… » : la suite du récit donne la réponse). Validée avec sa question.
-- L'appli la lit aujourd'hui dans le fichier de la leçon (pause_question, qui cite `banque`) ;
-- à l'étape 7, elle la prendra ici.

create table public.pauses_video (
  lecon        text primary key references public.lecons (id),
  question     text not null references public.questions (id),
  reponses     int[] not null check (array_length(reponses, 1) between 2 and 3),
  enonce_court text not null check (length(trim(enonce_court)) > 0),
  contexte     text,
  dit          text,
  retours      text[] not null,
  maj_le       timestamptz not null default now(),
  check (array_length(retours, 1) = array_length(reponses, 1))
);
comment on table public.pauses_video is 'La question du milieu d''une vidéo de récit : une question de la banque, ses réponses choisies, et les textes propres à la vidéo.';

-- Les réponses choisies existent, et une seule est la bonne.
create or replace function public.pause_video_avant() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  nb int;
  nb_bonnes int;
begin
  select count(*), count(*) filter (where correcte) into nb, nb_bonnes
    from public.reponses where question = new.question and rang = any (new.reponses);
  if nb <> array_length(new.reponses, 1) then
    raise exception 'Pause de % : une réponse choisie n''existe pas dans la question %.', new.lecon, new.question;
  end if;
  if nb_bonnes <> 1 then
    raise exception 'Pause de % : il faut exactement une bonne réponse (% trouvée(s)).', new.lecon, nb_bonnes;
  end if;
  new.maj_le := now();
  return new;
end $$;

create trigger pause_video_avant before insert or update on public.pauses_video
  for each row execute function public.pause_video_avant();

alter table public.pauses_video enable row level security;
grant select on public.pauses_video to authenticated;
grant insert, update, delete on public.pauses_video to authenticated;
create policy membres_lisent on public.pauses_video for select to authenticated using (public.est_membre());
create policy admin_ecrit on public.pauses_video for all to authenticated using (public.est_admin()) with check (public.est_admin());
