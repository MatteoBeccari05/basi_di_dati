USE ospedale;

-- 1
-- Mostra nome, cognome e stipendio dei medici che non compaiono in nessun accesso.
SELECT m.nome, m.cognome, m.stipendio
FROM medici m
LEFT JOIN accessi_pronto_soccorso a ON a.id_medico = m.id
WHERE a.id IS NULL;


-- 2
-- Mostra ID e note degli accessi che contengono la parola badge
SELECT id, note
FROM accessi_pronto_soccorso
WHERE note LIKE '%badge%';


-- 3
-- Mostra nome e cognome del medico (o dei medici) con più accessi di urgenza Rosso
SELECT m.nome, m.cognome, COUNT(*) AS accessi_rossi
FROM medici m
JOIN accessi_pronto_soccorso a ON a.id_medico = m.id
WHERE a.urgenza = 'Rosso'
GROUP BY m.id, m.nome, m.cognome
HAVING COUNT(*) >= ALL (
    SELECT COUNT(*)
    FROM accessi_pronto_soccorso
    WHERE urgenza = 'Rosso' AND id_medico IS NOT NULL
    GROUP BY id_medico
);


-- 4
-- Mostra cognome, stipendio, numero di accessi e rapporto stipendio/accessi registrati di ogni
-- medico, arrotondato a due decimali.
SELECT m.cognome,
       m.stipendio,
       COUNT(a.id) AS num_accessi,
       ROUND(m.stipendio / NULLIF(COUNT(a.id), 0), 2) AS stipendio_per_accesso
FROM medici m
LEFT JOIN accessi_pronto_soccorso a ON a.id_medico = m.id
GROUP BY m.id, m.cognome, m.stipendio
ORDER BY stipendio_per_accesso DESC;