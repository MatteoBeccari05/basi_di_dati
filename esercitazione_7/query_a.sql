USE ospedale;

-- 1
-- Mostra nome, cognome e ruolo (medico o paziente) di tutte le persone registrate, in ordine di cognome.
SELECT nome, cognome, 'medico' AS ruolo FROM medici
UNION ALL
SELECT nome, cognome, 'paziente' AS ruolo FROM pazienti
ORDER BY cognome;


-- 2
-- Mostra nome, cognome e stipendio dei 3 medici più pagati.
SELECT nome, cognome, stipendio
FROM medici
ORDER BY stipendio DESC
LIMIT 3;


-- 3
-- Mostra il numero di accessi e quanti di questi hanno un medico registrato.
SELECT COUNT(*) AS accessi_totali, COUNT(id_medico) AS accessi_con_medico
FROM accessi_pronto_soccorso;


-- 4
-- Mostra ID, data e urgenza degli accessi dal 31 ottobre 2026 fino alla fine del 1° novembre 2026
SELECT id, data_accesso, urgenza
FROM accessi_pronto_soccorso
WHERE data_accesso >= '2026-10-31' AND data_accesso <  '2026-11-02';