02/12/2026 22:59
Comparer des dates PostgreSQL
Comparer des dates PostgreSQL
https://gemini.google.com/app/f35c580e0d54c651
User prompt: Dans postgres, comment est-ce qu'on compare des dates?
Response: En PostgreSQL, comparer des dates (un type de données qui représente un jour calendaire sans heure ni fuseau horaire)
repose sur les opérateurs de comparaison standards (=, != ou <>, <, <=, >, >=), l'opérateur BETWEEN et des fonctions dédiées.
Les codes et les commentaires dans les exemples SQL ci-dessous sont en anglais, sans émojis, et les définitions techniques sont
indiquées entre parenthèses.
Opérateurs de comparaison directs
Vous pouvez comparer deux colonnes de type DATE, ou une colonne DATE avec une chaîne de caractères au format ISO (YYYY-MM-
DD, norme internationale d'écriture des dates) explicitement typée avec ::DATE (opérateur de conversion de type en PostgreSQL).
-- Select records created after a specific date
SELECT id, title, created_date
FROM articles
WHERE created_date > '2026-01-15'::DATE;
-- Compare two date columns directly
SELECT id, start_date, end_date
FROM events
WHERE end_date >= start_date;
Si vous comparez une colonne TIMESTAMP (horodatage avec heure) ou TIMESTAMPTZ (horodatage avec fuseau horaire) à une date,
convertissez l'horodatage avec ::DATE ou CAST(... AS DATE) pour éviter les surprises liées aux heures :
-- Compare only the calendar date portion of a timestamp
SELECT id, created_at
FROM logs
WHERE created_at::DATE = '2026-12-02'::DATE;
Plages de dates et fonctions utiles
Intervalle inclusif (BETWEEN) : WHERE event_date BETWEEN '2026-01-01'::DATE AND '2026-12-31'::DATE inclut
les deux bornes.
Date courante : CURRENT_DATE (fonction qui renvoie la date du jour selon le fuseau horaire de la session) permet de filtrer par
rapport à aujourd'hui, par exemple WHERE due_date < CURRENT_DATE.
Différence en jours : Soustraire deux valeurs DATE (end_date - start_date) renvoie un entier (INTEGER, type numérique
entier) représentant le nombre de jours écoulés.
Comparaison des approches courantes
MéthodeUsage typiquePoint de vigilance
Opérateurs <, <=, >, >=, =Filtrage ponctuel ou borne uniqueTypage explicite ::DATE conseillé sur les littéraux
BETWEEN ... AND ...Plage fermée (début et fin inclus)Vérifier l'ordre des bornes (date1 <= date2)
::DATE sur
TIMESTAMPTZIgnorer l'heure et le fuseau horairePeut désactiver l'utilisation d'un index simple sur la colonne brute
AGE(date1, date2)Écart exprimé en années, mois,
joursRenvoie un type INTERVAL (durée), pas un simple nombre de
jours
Quelle requête ou quel type de filtre de date cherchez-vous à écrire dans votre base ?
User prompt: select moyenne_par_etudiant.code, moyenne_par_etudiant.intitule,
round(avg(coalesce(moyenne_par_etudiant.moyenne)),2) as moyenne_promotion, count(case when
moyenne_par_etudiant.moyenne>=10 then 1 end) as nb_valide, count (moyenne_par_etudiant.moyenne.*) as nb_total_etudiant from
(select c.code, c.intitule, e.matricule, e.nom, e.prenom, round( sum (case when ev.type_evaluation = 'EXAMEN' then
coalesce(n.valeur,0)*0.6 when ev.type_evaluation = 'CC' then coalesce(n.valeur,0)*0.4 else 0 end ) ,2 ) as moyenne from note n join
evaluation ev on n.id_evaluation = ev.id_evaluation join cours c on ev.id_cours = c.id_cours right join etudiant e on n.id_etudiant =
e.id_etudiant where ev.date_evaluation < '2026-11-30'::DATE and ev.type_evaluation = 'EXAMEN' group by e.id_etudiant, e.matricule,
e.nom, e.prenom, c.code, c.intitule ) as moyenne_par_etudiant group by moyenne_par_etudiant.code, moyenne_par_etudiant.intitule;
Je ne sais pas pouquoi est-ce que ça bloque ni pourquoi est-ce que quand je met juste moyenne à la place, j'obtiens des résultats
ridicules
https://gemini.google.com/app/f35c580e0d54c651
1/602/12/2026 22:59
Comparer des dates PostgreSQL
Response: Votre requête bloque à cause d'une erreur de syntaxe (syntax error : faute d'écriture qui empêche le moteur SQL de
comprendre la requête) et produit des résultats faussés à cause du filtrage dans la sous-requête (subquery : requête imbriquée à
l'intérieur d'une autre requête).
Diagnostic des points bloquants et des écarts
Élément
COUNT(moyenne_par_etudiant.moyenne.*)
WHERE ... AND ev.type_evaluation =
'EXAMEN'
Jointures avec RIGHT JOIN etudiant
État actuel
moyenne
suivie de
.*
Filtre
uniquement
sur
'EXAMEN'
dans la
sous-
requête
RIGHT
JOIN placé
après des
JOIN
internes
Correction à envisagerExplication
Utiliser
COUNT(moyenne_par_etudiant.moyenne)
ou COUNT(*)moyenne est
une colonne
(valeur scalaire),
pas une table ou
un alias (alias
: nom
temporaire
donné à une
table ou
colonne) ; la
notation .*
provoque une
erreur de
syntaxe.
Retirer ev.type_evaluation = 'EXAMEN'
du WHEREEn filtrant
uniquement
l'examen, les
lignes de type
'CC' sont
écartées avant
le SUM(...),
donc le poids
0.4 * CC n'est
jamais calculé.
Vérifier l'ordre des jointures et l'effet du WHEREUne condition
dans le WHERE
sur une table
jointe peut
transformer une
jointure externe
(OUTER JOIN :
jointure qui
conserve les
lignes sans
correspondance)
en jointure
interne.
Pourquoi « juste moyenne » donne des résultats surprenants
Erreur de regroupement (GROUP BY : clause qui regroupe les lignes selon des colonnes) : Si vous sélectionnez moyenne
dans la requête externe sans l'englober dans une fonction d'agrégation (aggregate function : fonction qui résume plusieurs
lignes en une seule valeur, comme AVG ou COUNT), PostgreSQL refuse la requête car moyenne n'est pas dans le GROUP BY.
Différence entre COUNT(*) et COUNT(colonne) : COUNT(*) compte toutes les lignes du groupe, tandis que
COUNT(colonne) ignore les valeurs NULL (absence de donnée). Si vous comptez une colonne qui vaut NULL pour certains
étudiants, le total diffère du nombre de lignes.
Moyenne incomplète : Comme CC est exclu par le filtre sur 'EXAMEN', la somme ne reflète pas 0.4 * CC + 0.6 * examen.
Pistes de réflexion pour avancer
1. Dans la sous-requête, comment pouvez-vous garder à la fois les notes de CC et d'EXAMEN pour calculer 0.4 * CC + 0.6 *
   examen, tout en ne gardant que les cours dont l'examen a eu lieu avant le 2026-11-30 ?
2. L'énoncé précise qu'un étudiant qui n'a encore que sa note de CC pour un cours ne doit pas être compté : quel calcul ou condition
   dans la sous-requête permet de vérifier qu'une évaluation d'examen existe bien pour ce couple (cours, étudiant) ?
   User prompt: Je veux que tu vérifies toutes mes réponses de niveau 3 et plus
   Response: Voici le bilan détaillé de vos requêtes des niveaux 3 à 5 (exercices 10 à 18) par rapport aux consignes de l'énoncé.
   https://gemini.google.com/app/f35c580e0d54c651
   2/602/12/2026 22:59
   Comparer des dates PostgreSQL
   (Note : conformément à vos préférences, je diagnostique chaque exercice sans vous donner directement le code final corrigé, en
   gardant les exemples SQL en anglais, sans émojis et avec les termes techniques définis entre parenthèses).
   Niveau 3 : Agrégation
   ExerciceStatutDiagnostic et corrections à apporter
   10Presque
   bonLa logique est excellente (count(*)-count(n.valeur) donne bien les absents). Cependant,
   coalesce(n.valeur) (fonction qui renvoie le premier argument non nul) sans deuxième argument est
   invalide en PostgreSQL : il faut écrire coalesce(n.valeur, 0) (pour que l'absence compte pour 0 dans la
   moyenne).
   11CorrectRien à redire : le LEFT JOIN (jointure externe gauche qui conserve toutes les lignes de la table de gauche)
   suivi de count(e.id_groupe) renvoie bien 0 pour le groupe vide.
   Deux points manquent :
   12
   À
   corriger
1. Il manque les informations du cours et le type d'évaluation demandés implicitement pour identifier
   l'évaluation (joindre cours pour afficher c.code).
2. Même problème sur coalesce(n.valeur) sans le , 0.
   Niveau 4 : Expression CASE
   Exercice
   Statut
   Diagnostic et corrections à apporter
1. Colonnes manquantes : L'énoncé demande le matricule, le nom et le prénom de l'étudiant, mais vous
   n'avez sélectionné que les infos du cours et de la note.
   13
   À corriger
2. Jointure inutilement complexe : Le RIGHT JOIN etudiant à la fin est annulé par le WHERE c.code
   = 'MATH2'. Un simple JOIN (jointure interne) suffit puisque l'absent a déjà une ligne avec valeur = NULL
   dans note.
3. GROUP BY superflu : Il n'y a aucune fonction d'agrégation (aggregate function : fonction qui regroupe
   plusieurs lignes en une seule valeur) ici, le GROUP BY est donc inutile.
1. Il manque une colonne demandée par l'énoncé : le nombre de notes strictement inférieures à 10
   (count(case when n.valeur < 10 then 1 end)).
   14
   Incomplet
2. Ajoutez le code du cours (c.code) et le type d'évaluation (ev.type_evaluation) pour rendre le résultat
   lisible, et retirez le DISTINCT qui est redondant avec le GROUP BY.
   15
   Très bien
   Le calcul pondéré avec SUM(CASE ...) est parfaitement maîtrisé. Comme pour l'exercice 13, remplacez le
   RIGHT JOIN etudiant par un simple JOIN (plus propre et logique ici).
   Niveau 5 : Sous-requête dans FROM
   ExerciceStatutDiagnostic et corrections à apporter
   16CorrectLa structure avec sous-requête (subquery : requête imbriquée) fonctionne parfaitement et donnera bien 1
   ligne (moyenne, 8 validés, 14 au total). Nettoyez simplement le coalesce(moyenne) en avg(moyenne)
   (puisque moyenne n'est jamais NULL grâce au coalesce interne).
   17Très bienBonne réutilisation de la sous-requête de l'exercice 15. Vous pouvez ajouter un ORDER BY (clause de tri)
   pour afficher les mentions dans l'ordre logique plutôt qu'aléatoire.
   18IncompletDeux pièges de l'énoncé ne sont pas encore traités :
1. Le filtre de date : Les données sont figées au 30 novembre 2026, mais certaines évaluations de
   décembre ont déjà une ligne dans evaluation (sans notes). Votre condition date_evaluation <
   https://gemini.google.com/app/f35c580e0d54c651
   3/602/12/2026 22:59
   Exercice
   Comparer des dates PostgreSQL
   Statut
   Diagnostic et corrections à apporter
   '2026-11-30' exclut un examen qui aurait eu lieu le 30 novembre même (<=), et surtout ne filtre pas les
   cours qui n'ont eu que leur CC avant cette date.
2. L'indice de l'énoncé : "Un étudiant qui n'a encore que sa note de CC ne doit pas être compté : quel
   agrégat permet de le repérer ?" -> Pensez à filtrer les groupes (cours, étudiant) dans la sous-requête
   avec une clause HAVING (clause de filtre appliquée après un regroupement) sur le nombre d'évaluations ou
   la présence d'un 'EXAMEN'.
   Piste pour finaliser l'exercice 18
   Dans votre sous-requête de l'exercice 18, vous regroupez par étudiant et par cours (GROUP BY e.id_etudiant, ..., c.code,
   c.intitule). Si un étudiant a passé les deux évaluations (CC et EXAMEN) pour un cours donné, combien de lignes d'évaluation
   possède-t-il dans ce groupe ? Quelle clause HAVING pouvez-vous ajouter juste après le GROUP BY de la sous-requête pour éliminer les
   cours où l'étudiant n'a passé que le CC ?
   User prompt: scolarite=# select c.code, c.intitule ev.id_evaluation, ev.type_evaluation, round(avg(coalesce(n.valeur,0),2) as
   moyenne_arrondie from evaluation ev join cours c on ev.id_cour = c.id_cours join note n on ev.id_evaluation = n.id_evaluation group by
   ev.id_evaluation having (round(avg(coalesce(n.valeur,0),2)<11) order by moyenne_arrondie; scolarite(# Je ne comprends pas pourquoi
   ça s'est arrêter d'exécuter
   Response: Le prompt scolarite(# (invite de commande interactive de psql, le client en ligne de commande de PostgreSQL) indique
   que la requête n'est pas encore exécutée parce qu'une parenthèse ouvrante n'a pas été fermée (# signale un bloc ou une parenthèse
   ouverte en cours de saisie).
   Tant que psql ne voit pas la parenthèse fermante manquante suivie d'un point-virgule ;, il attend la suite de la commande.
   Ligne / ÉlémentÉtat actuelCorrection à
   envisagerExplication
   round(avg(coalesce(n.valeur,0),2)avg( n'est pas
   fermé avant ,2)Fermer avg(...)
   avant la virgule des
   décimales de
   roundIl manque une parenthèse fermante )
   pour clore la fonction d'agrégation
   (aggregate function : fonction qui
   résume plusieurs lignes en une seule
   valeur) avg.
   having
   (round(avg(coalesce(n.valeur,0),2)
   <11)Même
   parenthèse
   manquante dans
   avg(...)Fermer avg(...)
   avant ,2Même oubli de parenthèse fermante à
   l'intérieur de round(...).
   c.code, c.intituleAbsence de
   virgule après
   c.intituleAjouter une virgule
   après
   c.intituleSans virgule, ev.id_evaluation est
   interprété comme un alias (alias : nom
   temporaire donné à une colonne).
   on ev.id_cour = c.id_coursev.id_courVérifier le nom
   exact de la colonne
   dans evaluationLe nom de colonne attendu dans le
   schéma est id_cours.
   Dans psql, vous pouvez appuyer sur Ctrl + C pour annuler la saisie en cours et revenir à scolarite=#.
   Comment pouvez-vous vérifier visuellement que chaque fonction imbriquée (nested function : fonction placée à l'intérieur d'une
   autre fonction) comme round(avg(coalesce(...), 2)) a bien autant de parenthèses ouvrantes que fermantes ?
   User prompt: scolarite=# select c.code, c.intitule ev.id_evaluation, round(avg(coalesce(n.valeur,0),2)) as moyenne_arrondie from
   evaluation ev join cours c on ev.id_cours = c.id_cours join note n on ev.id_evaluation = n.id_evaluation group by ev.id_evaluation having
   (round(avg(coalesce(n.valeur,0),2))<11) order by moyenne_arrondie; ERROR: syntax error at or near "." LINE 3: ev.id_evaluation,
   Response: L'erreur vient d'une virgule manquante à la fin de la ligne 2 : PostgreSQL interprète ev comme un alias (alias : nom
   temporaire attribué à une colonne) pour c.intitule, puis bloque sur le point . de la ligne 3.
   LigneÉtat actuelCorrectionExplication
   Ligne
   2c.code, c.intitulec.code, c.intitule,Sans virgule, ev est pris pour
   l'alias de c.intitule et le
   point de
   ev.id_evaluation
   https://gemini.google.com/app/f35c580e0d54c651
   4/602/12/2026 22:59
   Ligne
   Comparer des dates PostgreSQL
   État actuel
   Correction
   Explication
   provoque une erreur de
   syntaxe (syntax error :
   faute d'écriture non reconnue
   par le moteur SQL).
   Lignes
   4 et 8
   round(avg(coalesce(n.valeur,0),2))
   round(avg(coalesce(n.valeur,0)),
2)
La fonction d'agrégation
(aggregate function :
fonction qui résume plusieurs
lignes en une seule valeur)
avg n'accepte qu'un seul
argument ; le 2 des
décimales appartient à
round.
Une fois la virgule ajoutée et les parenthèses de round ajustées, quelle autre clause de votre requête risque de provoquer une erreur
de regroupement (GROUP BY : clause qui regroupe les lignes selon des colonnes) par rapport aux colonnes sélectionnées en SELECT ?
User prompt: select c.code, c.intitule, ev.id_evaluation, round(avg(coalesce(n.valeur,0)),2) as moyenne_arrondie from evaluation ev join
cours c on ev.id_cours = c.id_cours join note n on ev.id_evaluation = n.id_evaluation group by ev.id_evaluation, ev.id_cours, c.code,
c.intitule, c.id_cours having (round(avg(coalesce(n.valeur,0)),2)<11) order by moyenne_arrondie; Je ne comprends pas pouquoi est-ce
que ça donne les 2 types en même temps au lieu de les fusionner. Maintenant, j'ai 12 lignes
Response: Vous obtenez 12 lignes parce que votre regroupement (GROUP BY : clause qui regroupe les lignes selon des colonnes) porte
sur ev.id_evaluation (l'identifiant unique de chaque évaluation).
Dans le schéma de la base, un cours possède deux évaluations distinctes (CC et EXAMEN), chacune avec son propre id_evaluation.
Comme vous regroupez par id_evaluation, PostgreSQL crée un groupe séparé pour chaque évaluation (CC d'un côté, EXAMEN de
l'autre) au lieu de regrouper par cours.
AspectRegroupement actuel (ev.id_evaluation)Regroupement par cours (c.id_cours)
Unité d'un groupeUne évaluation précise (CC ou EXAMEN)Un cours entier (toutes ses notes confondues)
Nombre de groupesJusqu'à 2 groupes par coursAu plus 1 groupe par cours
Affichage du typeChaque ligne est une évaluation distincteIl faudrait combiner ou préciser ev.type_evaluation
Remarquez aussi dans votre GROUP BY que ev.id_cours et c.id_cours apparaissent en double (c.id_cours est déjà dans le
regroupement).
Si vous voulez fusionner les notes par cours plutôt que par évaluation, quelle colonne de regroupement doit remplacer
ev.id_evaluation dans votre GROUP BY et votre SELECT ?
User prompt: Et maintenant?
Response: Les exercices 10, 11, 14, 15, 16 et 17 sont maintenant justes. Il reste trois ajustements précis à faire sur les exercices 12, 13
et 18.
ExerciceStatutDiagnostic et corrections à apporter
10CorrectLe coalesce(n.valeur, 0) corrige le calcul de la moyenne et le regroupement par évaluation donne les
16 lignes attendues.
11CorrectLe LEFT JOIN (jointure externe gauche qui conserve toutes les lignes de la table de gauche) et le
COUNT(e.id_groupe) renvoient bien 4 lignes avec 0 pour le groupe vide.
12À corrigerL'énoncé demande les évaluations (6 lignes attendues), pas les cours : en regroupant par ev.id_cours et
c.code, vous avez fusionné le CC et l'examen de chaque cours. Regroupez par ev.id_evaluation,
c.code, c.intitule et ev.type_evaluation.
13Presque
bonLe retrait du RIGHT JOIN et du GROUP BY rend la requête propre, mais il manque toujours l'identification de
l'étudiant (e.matricule, e.nom, e.prenom) dans le SELECT (clause de projection des colonnes).
14CorrectLes trois compteurs (moins de 10, au moins 10, et absents) sont bien présents sur les 16 évaluations. Vous
pouvez retirer distinct qui est inutile avec un GROUP BY.
15CorrectLe remplacement par un JOIN interne simplifie la requête tout en donnant les 14 moyennes pondérées
exactes.
https://gemini.google.com/app/f35c580e0d54c651
5/602/12/2026 22:59
Comparer des dates PostgreSQL
ExerciceStatutDiagnostic et corrections à apporter
16CorrectFonctionnel. Pensez juste à simplifier avg(coalesce(moyenne)) en avg(moyenne).
17CorrectFonctionnel.
18À corrigerVous avez remis and ev.type_evaluation = 'EXAMEN' dans le WHERE (clause de filtrage avant
regroupement) de la sous-requête : cela supprime toutes les notes de 'CC', donc la moyenne calculée n'est
que 0.6 * EXAMEN au lieu de 0.4 * CC + 0.6 * EXAMEN.
Comment résoudre le piège de l'exercice 18
Pour calculer la vraie moyenne pondérée (0.4 * CC + 0.6 * EXAMEN) tout en éliminant les cours qui n'ont eu que leur CC avant le
30 novembre :
1. Dans le WHERE de la sous-requête : Gardez uniquement le filtre de date (ev.date_evaluation <= '2026-11-30'::DATE)
   pour que les notes de CC et d'EXAMEN entrent toutes les deux dans le calcul SUM(CASE ...).
2. Dans le GROUP BY de la sous-requête : Retirez ev.type_evaluation afin que le CC et l'EXAMEN d'un même étudiant dans un
   même cours soient fusionnés dans le même groupe.
3. Dans le HAVING (clause de filtrage après regroupement) de la sous-requête : Filtrez les groupes qui contiennent bien les
   deux évaluations (COUNT(*) = 2 ou COUNT(ev.id_evaluation) = 2).
   Quel résultat obtenez-vous sur BDD2 une fois ces trois points modifiés dans la sous-requête de l'exercice 18 ?
   https://gemini.google.com/app/f35c580e0d54c651
   6/6

03/12/2026 00:29
Comparer des dates PostgreSQL
Comparer des dates PostgreSQL
https://gemini.google.com/app/f35c580e0d54c651
User prompt: pourquoi l'absent apparaît-il en tête avec ORDER BY valeur DESC, et comment le renvoyer à la fin ? *
Response: En PostgreSQL, un étudiant absent a une valeur NULL (absence de donnée) dans la colonne valeur. Par défaut, lors d'un tri
décroissant (DESC : tri du plus grand au plus petit), PostgreSQL place les valeurs NULL en tête (NULLS FIRST : règle qui met les valeurs nulles
avant les autres).
Pour placer l'absent à la fin, ajoutez NULLS LAST (option qui place les valeurs nulles après toutes les autres) à la fin de votre clause ORDER BY
(clause de tri des résultats) :
-- Sort grades from highest to lowest and place absent students last
SELECT e.matricule, e.nom, e.prenom, n.valeur
FROM note n
JOIN evaluation ev ON n.id_evaluation = ev.id_evaluation
JOIN cours c ON ev.id_cours = c.id_cours
JOIN etudiant e ON n.id_etudiant = e.id_etudiant
WHERE c.code = 'WEB1'
AND ev.type_evaluation = 'EXAMEN'
ORDER BY n.valeur DESC NULLS LAST;
Option de triComportement sur NULL
ORDER BY valeur DESCPlace NULL en premier par défaut (NULLS FIRST)
ORDER BY valeur DESC NULLS LASTPlace les notes décroissantes d'abord, puis NULL à la fin
ORDER BY valeur ASC NULLS FIRSTPlace NULL en premier lors d'un tri croissant (ASC : tri du plus petit au plus grand)
User prompt: Un camarade écrit CASE WHEN valeur >= 10 THEN 'Passable' WHEN valeur >= 16 THEN 'Très bien' … END. Pourquoi n'obtient-
il jamais Très bien ?
Response: Il n'obtient jamais 'Très bien' parce que l'expression CASE (CASE WHEN ... END : expression conditionnelle qui teste des
conditions les unes après les autres) s'arrête à la première condition vraie (TRUE : valeur logique vraie).
Toute note supérieure ou égale à 16 est aussi supérieure ou égale à 10. La condition WHEN valeur >= 10 est donc vraie en premier et
renvoie 'Passable', sans jamais atteindre WHEN valeur >= 16.
Comparaison des ordres de conditions
Ordre des WHENComportement pour valeur = 17Résultat
Du plus petit au plus grand (>= 10 avant >= 16)17 >= 10 est vrai en premier'Passable' (piège)
Du plus grand au plus petit (>= 16 avant >= 10)17 >= 16 est vrai en premier'Très bien'
Principe de correction
Placez toujours les seuils les plus élevés en premier (ordre décroissant) :
-- Evaluate highest grade thresholds first
SELECT valeur,
CASE
WHEN valeur >= 16 THEN 'Très bien'
WHEN valeur >= 14 THEN 'Bien'
WHEN valeur >= 12 THEN 'Assez bien'
WHEN valeur >= 10 THEN 'Passable'
ELSE 'Ajourné'
END AS mention
FROM note;
User prompt: Avec CASE WHEN valeur < 10 THEN 'Ajourné' ELSE 'Admis' END, quelle mention reçoit l'absent de MATH2, et pourquoi ? Et si
l'on retire le ELSE ? *
Response: Avec CASE WHEN valeur < 10 THEN 'Ajourné' ELSE 'Admis' END, l'absent de MATH2 reçoit la mention 'Admis'. Si l'on
retire la clause ELSE (branche par défaut exécutée lorsqu'aucune condition WHEN n'est vraie), il reçoit NULL (absence de valeur).
Pourquoi ce comportement en logique SQL
En SQL, NULL ne représente pas zéro, mais une valeur inconnue. Toute comparaison classique avec NULL (comme NULL < 10) ne renvoie ni
TRUE (vrai) ni FALSE (faux), mais UNKNOWN (inconnu, troisième valeur de la logique trivaluée du SQL).
https://gemini.google.com/app/f35c580e0d54c651
1/1003/12/2026 00:29
Comparer des dates PostgreSQL
Avec ELSE 'Admis' : La condition WHEN valeur < 10 s'évalue à UNKNOWN, ce qui n'est pas TRUE. Le moteur SQL ignore donc la
branche THEN 'Ajourné' et bascule automatiquement dans la branche ELSE, attribuant 'Admis' à un étudiant pourtant absent.
Sans ELSE : Lorsque aucune branche WHEN n'est vraie et qu'aucun ELSE n'est défini, le comportement standard d'une expression CASE
(expression conditionnelle en SQL) est de renvoyer NULL.
Expression écriteÉvaluation de NULL
< 10Résultat pour l'absent
(valeur IS NULL)
CASE WHEN valeur < 10 THEN 'Ajourné' ELSE 'Admis' ENDUNKNOWN (non vrai)'Admis'
CASE WHEN valeur < 10 THEN 'Ajourné' END (sans ELSE)UNKNOWN (non vrai)NULL
CASE WHEN valeur IS NULL THEN 'Absent' WHEN valeur < 10
THEN 'Ajourné' ELSE 'Admis' ENDTest IS NULL vrai en
premier'Absent'
Pour éviter ce piège, il faut toujours tester WHEN valeur IS NULL (opérateur dédié au test d'absence de valeur) en toute première position
du CASE, avant les comparaisons numériques.
User prompt: Pourquoi WHERE mention = 'Bien' est-il refusé quand mention est l'alias d'un CASE du même SELECT ? Donnez deux façons de
contourner le problème
Response: WHERE mention = 'Bien' est refusé parce qu'en SQL, la clause WHERE (clause de filtrage qui sélectionne les lignes avant
regroupement) est évaluée avant la clause SELECT (clause qui calcule et nomme les colonnes projetées).
Au moment où PostgreSQL exécute WHERE, l'alias (alias : nom temporaire attribué à une colonne ou expression) mention n'a pas encore été
créé. Il renvoie donc une erreur indiquant que la colonne mention n'existe pas.
Ordre logique d'exécution d'une requête
1. FROM et JOIN (jointure : opération qui combine des lignes de plusieurs tables selon une condition)
2. WHERE (filtrage ligne par ligne)
3. GROUP BY (regroupement des lignes selon des colonnes)
4. HAVING (filtrage après regroupement)
5. SELECT (calcul des expressions et création des alias)
6. ORDER BY (tri des résultats)
   Deux façons de contourner le problème
1. Utiliser une sous-requête dans FROM
   Vous calculez la colonne mention dans une sous-requête (subquery : requête imbriquée à l'intérieur d'une autre requête), puis vous filtrez sur
   l'alias mention dans la requête externe :
   -- Filter by the CASE alias using a subquery in FROM
   SELECT matricule, nom, prenom, valeur, mention
   FROM (
   SELECT e.matricule,
   e.nom,
   e.prenom,
   n.valeur,
   CASE
   WHEN n.valeur IS NULL THEN 'Absent'
   WHEN n.valeur < 10 THEN 'Ajourné'
   WHEN n.valeur < 12 THEN 'Passable'
   WHEN n.valeur < 14 THEN 'Assez bien'
   WHEN n.valeur < 16 THEN 'Bien'
   ELSE 'Très bien'
   END AS mention
   FROM note n
   JOIN evaluation ev ON n.id_evaluation = ev.id_evaluation
   JOIN cours c ON ev.id_cours = c.id_cours
   JOIN etudiant e ON n.id_etudiant = e.id_etudiant
   WHERE c.code = 'MATH2'
   AND ev.type_evaluation = 'EXAMEN'
   ) AS notes_avec_mention
   WHERE mention = 'Bien';
2. Répéter l'expression CASE directement dans WHERE
   Vous pouvez réécrire la même expression CASE (expression conditionnelle en SQL) dans la clause WHERE sans passer par l'alias :
   https://gemini.google.com/app/f35c580e0d54c651
   2/1003/12/2026 00:29
   Comparer des dates PostgreSQL
   -- Repeat the CASE condition directly in WHERE
   SELECT e.matricule, e.nom, e.prenom, n.valeur
   FROM note n
   JOIN evaluation ev ON n.id_evaluation = ev.id_evaluation
   JOIN cours c ON ev.id_cours = c.id_cours
   JOIN etudiant e ON n.id_etudiant = e.id_etudiant
   WHERE c.code = 'MATH2'
   AND ev.type_evaluation = 'EXAMEN'
   AND CASE
   WHEN n.valeur IS NULL THEN 'Absent'
   WHEN n.valeur < 10 THEN 'Ajourné'
   WHEN n.valeur < 12 THEN 'Passable'
   WHEN n.valeur < 14 THEN 'Assez bien'
   WHEN n.valeur < 16 THEN 'Bien'
   ELSE 'Très bien'
   END = 'Bien';
   ApprocheAvantageInconvénient
   Sous-requête dans FROML'expression CASE n'est écrite qu'une seule
   foisAjoute un niveau d'imbrication
   Répétition du CASE dans
   WHEREPas de sous-requêteDuplique la logique conditionnelle entre SELECT et
   WHERE
   User prompt: Pourquoi PostgreSQL refuse-t-il SELECT AVG(AVG(valeur)) FROM note GROUP BY id_etudiant
   Response: PostgreSQL refuse SELECT AVG(AVG(valeur)) FROM note GROUP BY id_etudiant parce que les fonctions d'agrégation
   (aggregate function : fonction qui résume plusieurs lignes en une seule valeur) ne peuvent pas être imbriquées directement l'une
   dans l'autre au même niveau de requête.
   Pourquoi cela échoue
   Lors de l'exécution d'une requête avec GROUP BY (clause qui regroupe les lignes selon des colonnes), PostgreSQL calcule d'abord les
   agrégats par groupe (AVG(valeur) pour chaque id_etudiant). Il ne peut pas appliquer un second agrégat (AVG(...)) directement sur le
   résultat brut d'un premier agrégat dans la même clause SELECT (clause qui calcule et projette les colonnes).
   Comment calculer la moyenne des moyennes par étudiant
   Utilisez une sous-requête (subquery : requête imbriquée à l'intérieur d'une autre requête) dans le FROM (clause qui indique la source des
   données) : la requête interne calcule la moyenne par id_etudiant, et la requête externe calcule la moyenne globale de ces moyennes.
   -- Compute the average of each student's average grade using a subquery
   SELECT AVG(moyenne_etudiant) AS moyenne_globale
   FROM (
   SELECT id_etudiant,
   AVG(valeur) AS moyenne_etudiant
   FROM note
   GROUP BY id_etudiant
   ) AS sous_requete;
   ApprocheRésultat en PostgreSQLExplication
   SELECT AVG(AVG(valeur)) ... GROUP
   BY id_etudiantRefusé (aggregate function calls
   cannot be nested)Imbrication directe interdite dans le même
   niveau
   AVG(...) externe sur sous-requête GROUP
   BY id_etudiantAcceptéChaque niveau d'agrégation s'exécute à son
   propre niveau de requête
   User prompt: moyenne de la promotion vaut 10,49, alors que la moyenne de toutes les notes de PROG1 vaut 10,56. Pourquoi ces deux
   nombres diffèrent-ils
   Response: Les deux nombres diffèrent à cause de la pondération inégale (weighted average : moyenne où chaque note possède un poids
   différent) entre le contrôle continu et l'examen, ainsi que de la façon dont les absents et les arrondis (rounding : approximation d'un nombre
   décimal) sont traités.
1. Différence de pondération (0,4 et 0,6 contre 0,5 et 0,5)
   Moyenne de la promotion (10,49) : Chaque étudiant a une moyenne calculée selon la règle 0,4 * CC + 0,6 * EXAMEN (poids de 40
   % pour le contrôle continu et 60 % pour l'examen). L'examen pèse donc 1,5 fois plus que le contrôle continu. Si les étudiants de PROG1
   ont globalement mieux réussi leur CC que leur examen, donner plus de poids à l'examen fait baisser la moyenne globale.
   https://gemini.google.com/app/f35c580e0d54c651
   3/1003/12/2026 00:29
   Comparer des dates PostgreSQL
   Moyenne brute de toutes les notes (10,56) : Un simple AVG(valeur) sur toutes les lignes de notes de PROG1 traite chaque note avec
   le même poids (0,5 * CC + 0,5 * EXAMEN). Il n'y a aucune distinction entre une note de CC et une note d'examen.
2. Impact des absences (NULL contre 0)
   Dans le calcul de la moyenne d'un étudiant, l'énoncé impose qu'une absence compte pour 0 (COALESCE(valeur, 0), fonction qui
   remplace une valeur manquante par zéro).
   Dans un simple AVG(valeur) sur la table note, PostgreSQL ignore les valeurs NULL (absence de donnée) au lieu de les compter
   comme 0, ce qui tire la moyenne brute vers le haut dès qu'un étudiant est absent.
3. Effet de l'arrondi intermédiaire
   Pour la moyenne de la promotion, chaque moyenne individuelle est d'abord arrondie à deux décimales (ROUND(..., 2)) avant que
   AVG(...) ne calcule la moyenne de ces moyennes arrondies, ce qui introduit un léger écart par rapport à une moyenne calculée
   directement sur des valeurs brutes.
   CritèreMoyenne de la promotion (10,49)Moyenne brute des notes (10,56)
   Poids des évaluations40 % pour CC, 60 % pour EXAMEN50 % pour CC, 50 % pour EXAMEN (poids
   égal)
   Traitement des
   absentsComptés comme 0 dans le calculIgnorés par AVG(valeur) s'il y a des NULL
   Étapes de calculMoyenne pondérée arrondie par étudiant, puis moyenne
   globaleMoyenne directe de toutes les notes
   confondues
   User prompt: Citez trois contraintes ou limites d'une sous-requête placée dans FROM, et l'écriture qui la rend plus lisible quand on en imbrique
   plusieurs
   Response: Une sous-requête (subquery : requête imbriquée à l'intérieur d'une autre requête) placée dans la clause FROM (table dérivée, ou
   derived table) est soumise à plusieurs contraintes strictes en PostgreSQL et devient difficile à lire lorsqu'on en imbrique plusieurs.
   Trois contraintes ou limites d'une sous-requête dans FROM
1. Alias obligatoire (table alias : nom temporaire attribué à la sous-requête) : PostgreSQL exige que toute sous-requête placée
   dans FROM reçoive un alias (par exemple AS sous_requete), sans quoi il renvoie une erreur de syntaxe (subquery in FROM must
   have an alias).
2. Noms de colonnes uniques et explicites : Toutes les colonnes renvoyées par la sous-requête doivent avoir un nom distinct. Si deux
   colonnes issues de jointures portent le même nom (par exemple nom pour l'étudiant et nom pour le groupe) ou si une expression calculée
   n'a pas d'alias, la requête externe ne peut pas les référencer sans ambiguïté.
3. Absence d'indexation directe et visibilité limitée : Une sous-requête dans FROM est une table temporaire calculée à la volée qui ne
   possède pas ses propres index (index : structure d'accélération de recherche en base de données), et elle ne peut pas être réutilisée à
   plusieurs endroits de la requête principale (il faut la réécrire si on en a besoin deux fois).
   L'écriture qui la rend plus lisible : la clause WITH (CTE)
   Pour éviter d'empiler plusieurs niveaux de parenthèses imbriquées, on utilise une CTE (Common Table Expression : expression de table
   commune introduite par le mot-clé WITH). Elle permet de nommer chaque étape intermédiaire en haut de la requête, de façon séquentielle et
   linéaire.
   -- Use a CTE (WITH clause) to make multi-step aggregation readable
   WITH moyenne_par_etudiant AS (
   SELECT c.code,
   e.id_etudiant,
   ROUND(
   SUM(
   CASE
   WHEN ev.type_evaluation = 'EXAMEN' THEN COALESCE(n.valeur, 0) * 0.6
   WHEN ev.type_evaluation = 'CC' THEN COALESCE(n.valeur, 0) * 0.4
   ELSE 0
   END
   ), 2
   ) AS moyenne
   FROM note n
   JOIN evaluation ev ON n.id_evaluation = ev.id_evaluation
   JOIN cours c ON ev.id_cours = c.id_cours
   JOIN etudiant e ON n.id_etudiant = e.id_etudiant
   WHERE c.code = 'PROG1'
   GROUP BY c.code, e.id_etudiant
   )
   SELECT ROUND(AVG(moyenne), 2) AS moyenne_promotion,
   https://gemini.google.com/app/f35c580e0d54c651
   4/1003/12/2026 00:29
   Comparer des dates PostgreSQL
   COUNT(CASE WHEN moyenne >= 10 THEN 1 END) AS nb_valide,
   COUNT(*) AS nb_total_etudiant
   FROM moyenne_par_etudiant;
   Comparaison entre sous-requête dans FROM et CTE (WITH)
   CritèreSous-requête dans FROMCTE (WITH nom AS (...))
   Sens de lectureDe l'intérieur vers l'extérieur (parenthèses imbriquées)Linéaire, de haut en bas (étape par étape)
   RéutilisationImpossible sans copier-coller le blocRéutilisable plusieurs fois dans la requête principale
   Lisibilité sur 2+ niveauxFaible dès deux niveaux d'imbricationÉlevée grâce au découpage nommé
   User prompt: donne moi un exemple où on imbrique plusieurs sub-querry
   Response: Voici un exemple à trois niveaux d'imbrication (nested subquery : sous-requête placée à l'intérieur d'une autre sous-requête) sur
   la base scolarite pour calculer la répartition des mentions en PROG1.
   Les codes et commentaires SQL sont en anglais, sans émojis, et les définitions techniques sont placées entre parenthèses.
   -- Level 3 (outer): count how many students received each mention in PROG1
   SELECT mention,
   COUNT(*) AS nb_etudiants
   FROM (
   -- Level 2 (middle): assign a mention based on each student's weighted average
   SELECT matricule,
   nom,
   prenom,
   moyenne,
   CASE
   WHEN moyenne < 10 THEN 'Ajourné'
   WHEN moyenne < 12 THEN 'Passable'
   WHEN moyenne < 14 THEN 'Assez bien'
   WHEN moyenne < 16 THEN 'Bien'
   ELSE 'Très bien'
   END AS mention
   FROM (
   -- Level 1 (inner): compute each student's weighted average (0.4 * CC + 0.6 * EXAMEN)
   SELECT e.matricule,
   e.nom,
   e.prenom,
   ROUND(
   SUM(
   CASE
   WHEN ev.type_evaluation = 'EXAMEN' THEN COALESCE(n.valeur, 0) * 0.6
   WHEN ev.type_evaluation = 'CC' THEN COALESCE(n.valeur, 0) * 0.4
   ELSE 0
   END
   ), 2
   ) AS moyenne
   FROM note n
   JOIN evaluation ev ON n.id_evaluation = ev.id_evaluation
   JOIN cours c ON ev.id_cours = c.id_cours
   JOIN etudiant e ON n.id_etudiant = e.id_etudiant
   WHERE c.code = 'PROG1'
   GROUP BY e.id_etudiant, e.matricule, e.nom, e.prenom
   ) AS moyennes_etudiants
   ) AS mentions_etudiants
   GROUP BY mention
   ORDER BY nb_etudiants DESC;
   Comment fonctionne cette imbrication en trois étapes
   Sous-requête interne (niveau 1) : Regroupe les notes de PROG1 par étudiant et produit une ligne par étudiant avec sa moyenne
   pondérée (moyenne).
   Sous-requête intermédiaire (niveau 2) : Lit moyennes_etudiants (table dérivée : résultat temporaire issu d'une sous-requête dans
   FROM) et traduit chaque moyenne numérique en libellé (mention) via CASE.
   Requête externe (niveau 3) : Lit mentions_etudiants et regroupe par mention pour compter le nombre d'étudiants dans chaque
   catégorie.
   https://gemini.google.com/app/f35c580e0d54c651
   5/1003/12/2026 00:29
   Comparer des dates PostgreSQL
   NiveauRôle de la requêteCe qu'elle produit
   Niveau 1 (interne)Calculer 0,4 * CC + 0,6 * EXAMEN par étudiant1 ligne par étudiant avec moyenne
   Niveau 2 (intermédiaire)Transformer moyenne en mention (CASE)1 ligne par étudiant avec mention
   Niveau 3 (externe)Compter les lignes par mention (GROUP BY)1 ligne par mention présente
   Si vous deviez ajouter un quatrième niveau pour filtrer uniquement les mentions ayant au moins 3 étudiants, quelle clause (WHERE ou HAVING :
   filtre appliqué après un regroupement) placeriez-vous au-dessus de cette requête ?
   User prompt: et avec un with, ça donne quoi.?
   Response: Avec une clause WITH (CTE, expression de table commune : bloc de requête nommé temporairement au début d'une instruction
   SQL pour structurer le code), les trois niveaux imbriqués deviennent une suite linéaire d'étapes faciles à lire de haut en bas.
   WITH moyennes_etudiants AS (
   -- Step 1: compute each student's weighted average in PROG1 (0.4 * CC + 0.6 * EXAMEN)
   SELECT e.matricule,
   e.nom,
   e.prenom,
   ROUND(
   SUM(
   CASE
   WHEN ev.type_evaluation = 'EXAMEN' THEN COALESCE(n.valeur, 0) * 0.6
   WHEN ev.type_evaluation = 'CC' THEN COALESCE(n.valeur, 0) * 0.4
   ELSE 0
   END
   ), 2
   ) AS moyenne
   FROM note n
   JOIN evaluation ev ON n.id_evaluation = ev.id_evaluation
   JOIN cours c ON ev.id_cours = c.id_cours
   JOIN etudiant e ON n.id_etudiant = e.id_etudiant
   WHERE c.code = 'PROG1'
   GROUP BY e.id_etudiant, e.matricule, e.nom, e.prenom
   ),
   mentions_etudiants AS (
   -- Step 2: assign a mention to each student based on their average
   SELECT matricule,
   nom,
   prenom,
   moyenne,
   CASE
   WHEN moyenne < 10 THEN 'Ajourné'
   WHEN moyenne < 12 THEN 'Passable'
   WHEN moyenne < 14 THEN 'Assez bien'
   WHEN moyenne < 16 THEN 'Bien'
   ELSE 'Très bien'
   END AS mention
   FROM moyennes_etudiants
   )
   -- Step 3: count students per mention
   SELECT mention,
   COUNT(*) AS nb_etudiants
   FROM mentions_etudiants
   GROUP BY mention
   ORDER BY nb_etudiants DESC;
   Ce qui change dans l'écriture
   Un seul mot-clé WITH : On écrit WITH uniquement devant la première CTE, puis on sépare les étapes suivantes par une simple virgule ,
   (ici entre moyennes_etudiants et mentions_etudiants).
   Lecture séquentielle : Chaque bloc peut lire le résultat des blocs déclarés juste au-dessus de lui (mentions_etudiants lit
   moyennes_etudiants, puis le SELECT final lit mentions_etudiants).
   Même résultat exact : Le moteur PostgreSQL exécute la même logique et renvoie exactement les 4 lignes attendues pour PROG1.
   CritèreSous-requêtes imbriquées (FROM (...))CTE (WITH ... AS (...))
   Ordre d'écritureDe l'extérieur vers l'intérieur (niveau 3 puis 2 puis 1)Chronologique (étape 1 puis 2 puis 3)
   Syntaxe entre étapesParenthèses emboîtées et alias à la fin de chaque blocNom déclaré en tête, séparé par une virgule
   https://gemini.google.com/app/f35c580e0d54c651
   6/1003/12/2026 00:29
   Comparer des dates PostgreSQL
   CritèreSous-requêtes imbriquées (FROM (...))CTE (WITH ... AS (...))
   MaintenanceDifficile d'ajouter ou déplacer un niveauAjout d'une étape intermédiaire sans toucher aux autres
   Pour reprendre la question précédente avec cette écriture : si vous vouliez ajouter une étape filtrant uniquement les mentions ayant au moins 3
   étudiants, comment écririez-vous soit une 3e CTE, soit un filtre directement dans le SELECT final ?
   User prompt: Je veux que tu rajoute les commentaires suivant cette instruction: exercice-synthese.sql : les 18 requêtes, chacune précédée d'un
   commentaire avec son numéro, le nombre de lignes obtenu et, pour les niveaux 3 à 5, ce qui a été demandé à l'IA ou « sans IA »
   Response: Voici le script exercice-synthese.sql avec un commentaire d'en-tête avant chaque requête indiquant son numéro, le nombre
   de lignes attendu selon l'énoncé et, pour les niveaux 3 à 5 (exercices 10 à 18), l'usage de l'IA.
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
   https://gemini.google.com/app/f35c580e0d54c651
   7/1003/12/2026 00:29
   Comparer des dates PostgreSQL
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
   https://gemini.google.com/app/f35c580e0d54c651
   8/1003/12/2026 00:29
   Comparer des dates PostgreSQL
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
   -- 18: 7 rows | AI: date comparison in Postgres, debugging query errors/weird results, and filtering CC-on
   select
   moyenne_par_etudiant.code, moyenne_par_etudiant.intitule,
   round(avg(coalesce(moyenne_par_etudiant.moyenne)),2) as moyenne_promotion,
   count(case when moyenne_par_etudiant.moyenne>=10 then 1 end) as nb_valide,
   count (moyenne_par_etudiant.moyenne) as nb_total_etudiant
   from
   (select
   c.code, c.intitule,
   e.matricule, e.nom, e.prenom,
   https://gemini.google.com/app/f35c580e0d54c651
   9/1003/12/2026 00:29
   Comparer des dates PostgreSQL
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
   À la fin de la requête 18, having(COUNT(ev.id_evaluation) = 2 a une parenthèse ouvrante sans sa parenthèse fermante avant ) as
   moyenne_par_etudiant : comment comptez-vous la refermer pour que PostgreSQL exécute le bloc sans erreur ?
   https://gemini.google.com/app/f35c580e0d54c651
   10/10
