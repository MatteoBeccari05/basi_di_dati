USE ospedale;

-- 1
-- Mostra nome e cognome del medico, data e note degli accessi della notte di Halloween. 
SELECT m.nome, m.cognome, a.data_accesso, a.note
FROM accessi_pronto_soccorso a
LEFT JOIN medici m ON m.id = a.id_medico
WHERE a.data_accesso >= '2026-10-31 20:00:00' AND a.data_accesso <  '2026-11-01 06:00:00';


-- 2 
-- Mostra cognome e numero di accessi di ogni medico, anche di chi non ne ha.
SELECT m.cognome, COUNT(a.id) AS num_accessi
FROM medici m
LEFT JOIN accessi_pronto_soccorso a ON a.id_medico = m.id
GROUP BY m.id, m.cognome
ORDER BY num_accessi DESC;


-- 3
-- Mostra reparto e numero di accessi dei reparti con almeno 2 accessi.
SELECT m.reparto, COUNT(a.id) AS num_accessi
FROM medici m
JOIN accessi_pronto_soccorso a ON a.id_medico = m.id
GROUP BY m.reparto
HAVING COUNT(a.id) >= 2;


-- 4
-- Mostra nome e cognome del paziente e gli ID dei due accessi, per i pazienti tornati in pronto
-- soccorso entro 24 ore dall'accesso precedente.
SELECT p.nome, p.cognome, a1.id AS primo_accesso, a2.id AS secondo_accesso
FROM accessi_pronto_soccorso a1
JOIN accessi_pronto_soccorso a2
  ON  a2.id_paziente  = a1.id_paziente
  AND a2.data_accesso > a1.data_accesso
  AND a2.data_accesso <= a1.data_accesso + INTERVAL 24 HOUR
JOIN pazienti p ON p.id = a1.id_paziente;
