USE scuola_musica;

-- 1
-- Mostra data_ora e strumento delle lezioni dell'allievo il cui cognome inizia per 'Ros', in ordine di data.
-- Aggiungi una colonna che indichi se la lezione è 'pagata' o 'da pagare'.
SELECT l.data_ora, s.nome AS strumento, CASE WHEN l.pagata THEN 'pagata' ELSE 'da pagare' END AS stato
FROM lezione l
JOIN allievo a   ON a.id = l.id_allievo
JOIN strumento s ON s.id = l.id_strumento
WHERE a.cognome LIKE 'Ros%'
ORDER BY l.data_ora;


-- 2
-- Le lezioni impossibili: mostra id, cognome dell'insegnante e nome dello strumento delle lezioni in cui 
-- l'insegnante non ha la competenza per quello strumento.
SELECT l.id, i.cognome AS cognome_insegnante, s.nome AS strumento
FROM lezione l
JOIN insegnante i ON i.id = l.id_insegnante
JOIN strumento s  ON s.id = l.id_strumento
WHERE NOT EXISTS (SELECT 1 FROM insegnante_strumento ist WHERE ist.id_insegnante = l.id_insegnante AND ist.id_strumento  = l.id_strumento);


-- 3
-- Mostra i cognomi che compaiono sia tra gli insegnanti sia tra gli allievi.
SELECT DISTINCT i.cognome
FROM insegnante i
WHERE EXISTS (SELECT 1 FROM allievo a WHERE a.cognome = i.cognome);


-- 4
-- Mostra nome e cognome di tutti gli allievi con le eventuali lezioni (data_ora, nome dello strumento,
-- cognome dell'insegnante), anche per chi non ne ha
SELECT a.nome, a.cognome, l.data_ora, s.nome AS strumento, i.cognome AS cognome_insegnante
FROM allievo a
LEFT JOIN lezione l    ON l.id_allievo    = a.id
LEFT JOIN strumento s  ON s.id            = l.id_strumento
LEFT JOIN insegnante i ON i.id            = l.id_insegnante
ORDER BY a.id, l.data_ora;


-- 5
-- Mostra cognome e numero di allievi diversi degli insegnanti che hanno fatto lezione ad almeno 3
-- allievi diversi. Aggiungi una colonna fascia che indichi se la lezione è di 'mattina' (prima delle 13),
-- 'pomeriggio' (dalle 13 alle 18) o 'sera' (dalle 18 in poi)
SELECT i.cognome,
       CASE
         WHEN HOUR(l.data_ora) < 13 THEN 'mattina'
         WHEN HOUR(l.data_ora) < 18 THEN 'pomeriggio'
         ELSE 'sera'
       END AS fascia,
       COUNT(DISTINCT l.id_allievo) AS allievi_diversi
FROM insegnante i
JOIN lezione l ON l.id_insegnante = i.id
WHERE i.id IN (SELECT id_insegnante FROM lezione GROUP BY id_insegnante HAVING COUNT(DISTINCT id_allievo) >= 3)
GROUP BY i.id, i.cognome, fascia
ORDER BY i.cognome, fascia;