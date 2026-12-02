-- 1: 5 rows
select
    c.niveau, c.id_cours, c.code, c.intitule, c.coefficient
from cours c
where c.niveau = 'L2'
order by c.coefficient desc, c.code;

-- 2: 1 row
select
    e.id_etudiant, e.matricule, e.nom, e.prenom, e.id_groupe
from etudiant e
         left join groupe g on g.id_groupe = e.id_groupe
where e.id_groupe is null;

-- 3: 14 rows
select
    c.code, ev.type_evaluation, e.matricule, e.nom, e.prenom, n.valeur
from cours c
         join evaluation ev on ev.id_cours = c.id_cours
         join note n on n.id_evaluation = ev.id_evaluation
         join etudiant e on n.id_etudiant = e.id_etudiant
where c.code = 'WEB1'
  and ev.type_evaluation = 'EXAMEN'
order by n.valeur desc nulls last;

-- 4: 10 rows
select
    c.code, c.id_cours, c.intitule, en.nom, en.prenom
from cours c
         left join enseignant en on en.id_enseignant = c.id_enseignant;

-- 5: 10 rows
select
    c.code, c.id_cours, c.intitule, en.nom, en.prenom
from enseignant en
         right join cours c on en.id_enseignant = c.id_enseignant;

-- 6: 1 row
select
    en.id_enseignant, en.nom, en.prenom, en.email
from enseignant en
         left join cours c on en.id_enseignant = c.id_enseignant
where c.id_cours is null;

-- 7: 25 rows
select
    g.nom as nom_groupe, e.matricule, e.nom, e.prenom
from etudiant e
         left join groupe g on e.id_groupe = g.id_groupe
group by g.nom, e.nom, e.prenom, e.matricule;

-- 8: 2 rows
select
    e.id_etudiant, e.matricule, e.nom, e.prenom, n.valeur
from note n
         right join etudiant e on e.id_etudiant = n.id_etudiant
where n.id_etudiant is null;

-- 9: 2 rows
select
    c.intitule, ev.id_evaluation
from cours c
         join evaluation ev on c.id_cours = ev.id_cours
         left join note n on ev.id_evaluation = n.id_evaluation
where n.id_evaluation is null;

-- 10: 16 rows | AI: verification of level 3+ queries and coalesce(n.valeur, 0) fix
select
    c.code, c.intitule, ev.type_evaluation,
    count (n.valeur) as nb_note,
    count (*) - count(n.valeur) as nb_absents,
    round(avg(coalesce(n.valeur,0)),2) as moyenne_arrondie
from evaluation ev
         join cours c on ev.id_cours = c.id_cours
         join note n on ev.id_evaluation = n.id_evaluation
group by c.code, c.intitule, c.id_cours, ev.type_evaluation
order by c.code;

-- 11: 4 rows | sans IA (initial query; checked during level 3+ review)
select
    g.id_groupe, g.nom as nom_groupe, count (e.id_groupe) as nb_etudiant
from groupe g
         left join etudiant e on e.id_groupe = g.id_groupe
group by g.id_groupe;

-- 12: 6 rows | AI: level 3+ review, psql syntax/parentheses debugging, and GROUP BY adjustment
select
    c.code, c.intitule,
    round(avg(coalesce(n.valeur,0)),2) as moyenne_arrondie
from evaluation ev
         join cours c on ev.id_cours = c.id_cours
         join note n on ev.id_evaluation = n.id_evaluation
group by ev.id_cours, c.code, c.intitule, c.id_cours
having (round(avg(coalesce(n.valeur,0)),2)<11)
order by moyenne_arrondie;

-- 13: 9 rows | AI: level 3+ review and student columns addition
select
    e.matricule, e.nom, e.prenom,
    c.code,
    c.intitule,
    ev.id_evaluation, n.valeur,
    case
        when n.valeur is null then 'Absent'
        when n.valeur< 10 then 'Ajourné'
        when n.valeur>= 10 and n.valeur<12 then 'Passable'
        when n.valeur>= 12 and n.valeur<14 then 'Assez bien'
        when n.valeur>= 14 and n.valeur<16 then 'Bien'
        else 'Très bien'
        end
        as mention
from note n
         join evaluation ev on ev.id_evaluation = n.id_evaluation
         join cours c on ev.id_cours = c.id_cours
         join etudiant e on n.id_etudiant = e.id_etudiant
where ev.type_evaluation= 'EXAMEN'
  and c.code = 'MATH2'
order by n.valeur desc nulls last;

-- 14: 16 rows | AI: level 3+ review and missing count below 10
select
    distinct ev.id_evaluation,
             count(case when n.valeur < 10 then 1 end) as nb_ajourne,
             count(case when n.valeur>=10 then 1 end) as nb_reussite,
             count(*) - count(n.valeur) as nb_absent
from note n
         join evaluation ev on n.id_evaluation = ev.id_evaluation
group by ev.id_evaluation;

-- 15: 14 rows | AI: level 3+ review
select
    c.code,
    e.matricule, e.nom, e.prenom,
    round(
            sum
            (case
                 when ev.type_evaluation = 'EXAMEN' then coalesce(n.valeur,0)*0.6
                 when ev.type_evaluation = 'CC' then coalesce(n.valeur,0)*0.4
                 else 0
                end
            )
        ,2
    ) as moyenne
from note n
         join evaluation ev on n.id_evaluation = ev.id_evaluation
         join cours c on ev.id_cours = c.id_cours
         join etudiant e on n.id_etudiant = e.id_etudiant
where c.code = 'PROG1'
group by e.id_etudiant, e.matricule, e.nom, e.prenom, c.code
order by moyenne desc;

-- 16: 1 row | AI: level 3+ review
select
    round(avg(coalesce(moyenne)),2) as moyenne_promotion,
    count(case when moyenne>=10 then 1 end) as nb_valide,
    count (*) as nb_total_etudiant
from
    (select
         c.code,
         e.matricule, e.nom, e.prenom,
         round(
                 sum
                 (case
                      when ev.type_evaluation = 'EXAMEN' then coalesce(n.valeur,0)*0.6
                      when ev.type_evaluation = 'CC' then coalesce(n.valeur,0)*0.4
                      else 0
                     end
                 )
             ,2
         ) as moyenne
     from note n
              join evaluation ev on n.id_evaluation = ev.id_evaluation
              join cours c on ev.id_cours = c.id_cours
              join etudiant e on n.id_etudiant = e.id_etudiant
     where c.code = 'PROG1'
     group by e.id_etudiant, e.matricule, e.nom, e.prenom, c.code
    ) as moyenne_par_moyenneetudiant;

-- 17: 4 rows | AI: level 3+ review
select
    case
        when me.moyenne< 10 then 'Ajourné'
        when me.moyenne>= 10 and me.moyenne<12 then 'Passable'
        when me.moyenne>= 12 and me.moyenne<14 then 'Assez bien'
        when me.moyenne>= 14 and me.moyenne<16 then 'Bien'
        else 'Très bien'
        end as mention,
    count (*) as nb_par_mention
from
    (select
         c.code,
         e.id_etudiant, e.matricule, e.nom, e.prenom,
         round(
                 sum
                 (case
                      when ev.type_evaluation = 'EXAMEN' then coalesce(n.valeur,0)*0.6
                      when ev.type_evaluation = 'CC' then coalesce(n.valeur,0)*0.4
                      else 0
                     end
                 )
             ,2
         ) as moyenne
     from note n
              join evaluation ev on n.id_evaluation = ev.id_evaluation
              join cours c on ev.id_cours = c.id_cours
              join etudiant e on n.id_etudiant = e.id_etudiant
     where c.code = 'PROG1'
     group by e.id_etudiant, e.matricule, e.nom, e.prenom, c.code
    ) as me
group by mention;

-- 18: 7 rows | AI: date comparison in Postgres, debugging query errors/weird results, and filtering CC-only rows
select
    moyenne_par_etudiant.code, moyenne_par_etudiant.intitule,
    round(avg(coalesce(moyenne_par_etudiant.moyenne)),2) as moyenne_promotion,
    count(case when moyenne_par_etudiant.moyenne>=10 then 1 end) as nb_valide,
    count (moyenne_par_etudiant.moyenne) as nb_total_etudiant
from
    (select
         c.code, c.intitule,
         e.matricule, e.nom, e.prenom,
         round(
                 sum
                 (case
                      when ev.type_evaluation = 'EXAMEN' then coalesce(n.valeur,0)*0.6
                      when ev.type_evaluation = 'CC' then coalesce(n.valeur,0)*0.4
                      else 0
                     end
                 )
             ,2
         ) as moyenne
     from note n
              join evaluation ev on n.id_evaluation = ev.id_evaluation
              join cours c on ev.id_cours = c.id_cours
              join etudiant e on n.id_etudiant = e.id_etudiant
     where ev.date_evaluation <= '2026-11-30'::DATE
     group by e.id_etudiant, e.matricule, e.nom, e.prenom, c.code, c.intitule
     having(COUNT(ev.id_evaluation) = 2
         ) as moyenne_par_etudiant
     group by moyenne_par_etudiant.code, moyenne_par_etudiant.intitule;