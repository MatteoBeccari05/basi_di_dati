USE scuola_musica;

-- 1 
-- Mostra nome, cognome e importo ancora da pagare di ogni allievo con lezioni non pagate, a 30 euro l'ora.
SELECT a.nome, a.cognome, SUM(l.durata_min) / 60 * 30 AS importo_da_pagare
FROM allievo a 
JOIN lezione l ON l.id_allievo = a.id
WHERE pagata = FALSE
GROUP BY a.id;


-- 2 
-- Mostra, per ogni giorno in cui ci sono state lezioni, la data e il numero di lezioni, in ordine di data.
SELECT DATE(data_ora) AS giorno, COUNT(*) AS numero_lezioni
FROM lezione
GROUP BY DATE(data_ora)
ORDER BY giorno;


-- 3 
-- Mostra nome e cognome degli allievi in una sola colonna in maiuscolo e, alla data del 2026-03-31, se sono maggiorenni o minorenni.
SELECT UPPER(CONCAT(nome, ' ', cognome)) AS allievo,
       CASE
         WHEN TIMESTAMPDIFF(YEAR, data_nascita, '2026-03-31') >= 18
           THEN 'maggiorenne'
         ELSE 'minorenne'
       END AS stato
FROM allievo;


-- 4
-- Mostra data_ora, cognome dell'allievo e cognome dell'insegnante delle 5 lezioni più recenti.
SELECT l.data_ora, a.cognome AS allievo, i.cognome AS insegnante
FROM lezione l
JOIN allievo a ON a.id = l.id_allievo
JOIN insegnante i ON i.id = l.id_insegnante
ORDER BY data_ora DESC
LIMIT 5;


-- 5
-- Mostra nome, numero di lezioni e ore totali (arrotondate a 1 decimale) dei 3 strumenti con più ore di
-- lezione pagate (con almeno 2 lezioni pagate) in ordine decrescente di ore.
SELECT s.nome, COUNT(*) AS num_lezioni, ROUND(SUM(l.durata_min) / 60, 1) AS ore_totali
FROM strumento s
JOIN lezione l ON l.id_strumento = s.id
WHERE l.pagata = TRUE
GROUP BY s.id, s.nome
HAVING COUNT(*) >= 2
ORDER BY ore_totali DESC
LIMIT 3;
