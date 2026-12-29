USE ultimo_giocatore;
-- L1
SELECT COUNT(*) AS L1 FROM giocatori
WHERE stato = 'in gara' AND (eta > 60 OR (motivo = 'Debiti' AND id_squadra IS NULL));
-- L2
SELECT p.id, p.nome, AVG(r.tempo_sec) AS tempo_medio FROM prove p JOIN risultati r ON r.id_prova = p.id
WHERE r.esito = 'superata' GROUP BY p.id, p.nome ORDER BY tempo_medio DESC LIMIT 1;
-- L3
SELECT CASE WHEN eta < 30 THEN 'giovani' WHEN eta < 60 THEN 'adulti' ELSE 'senior' END AS fascia,
       COUNT(*) AS totale, SUM(stato='in gara') AS in_gara,
       ROUND(100*SUM(CASE WHEN stato='in gara' THEN 1 ELSE 0 END)/COUNT(*),1) AS perc
FROM giocatori GROUP BY fascia ORDER BY perc DESC;
-- L4
SELECT SUM(id) AS L4 FROM (SELECT s.id FROM squadre s JOIN giocatori g ON g.id_squadra = s.id
  WHERE g.stato = 'in gara' GROUP BY s.id HAVING COUNT(*) >= 3) t;
-- L5
SELECT COUNT(*) AS L5 FROM alleanze a1 JOIN alleanze a2
  ON a1.proponente = a2.destinatario AND a1.destinatario = a2.proponente
WHERE a1.proponente < a1.destinatario;
-- L6
WITH tot AS (SELECT g.numero, g.id_squadra, SUM(r.punti) AS punti
             FROM giocatori g JOIN risultati r ON r.numero_giocatore = g.numero
             WHERE g.id_squadra IS NOT NULL GROUP BY g.numero, g.id_squadra)
SELECT COUNT(*) AS L6 FROM tot t WHERE t.punti > (SELECT AVG(t2.punti) FROM tot t2 WHERE t2.id_squadra = t.id_squadra);
-- L7 divisione: giocatori che hanno superato tutte le prove individuali
SELECT COUNT(*) AS L7 FROM giocatori g WHERE NOT EXISTS (
  SELECT * FROM prove p WHERE p.tipo = 'individuale' AND NOT EXISTS (
    SELECT * FROM risultati r WHERE r.numero_giocatore = g.numero AND r.id_prova = p.id AND r.esito = 'superata'));
-- L8 finestra
WITH classifica AS (
  SELECT id_prova, numero_giocatore, RANK() OVER (PARTITION BY id_prova ORDER BY punti DESC) AS pos FROM risultati)
, vittorie AS (SELECT numero_giocatore, COUNT(*) AS n FROM classifica WHERE pos = 1 GROUP BY numero_giocatore)
SELECT SUM(numero_giocatore) AS L8 FROM vittorie WHERE n = (SELECT MAX(n) FROM vittorie);
-- L9
WITH eliminazioni AS (
  SELECT r.numero_giocatore, p.giorno AS giorno_elim FROM risultati r JOIN prove p ON p.id = r.id_prova WHERE r.esito = 'eliminato')
SELECT z.id_staff AS L9, COUNT(*) AS razioni_sospette FROM razioni z
JOIN eliminazioni e ON e.numero_giocatore = z.numero_giocatore
WHERE z.giorno > e.giorno_elim GROUP BY z.id_staff ORDER BY razioni_sospette DESC;

-- Codici di sblocco: L1=6 L2=6 L3=adulti L4=10 L5=5 L6=43 L7=25 L8=109 L9=7
