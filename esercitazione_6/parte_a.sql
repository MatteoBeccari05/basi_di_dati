USE scuola_musica;

-- 1
-- Mostra nome, cognome ed email degli insegnanti con email del dominio @scuolamusica.it.
SELECT nome, cognome, email
FROM insegnante 
WHERE email LIKE "%scuolamusica.it";


-- 2
-- Mostra nome, cognome e data di nascita degli allievi nati negli anni 2010-2019.
SELECT nome, cognome, data_nascita
FROM allievo
WHERE YEAR(data_nascita) BETWEEN 2010 AND 2019;


-- 3
-- Mostra id, data_ora e durata_min delle lezioni non pagate di durata tra 45 e 60 minuti, estremi inclusi.
SELECT id, data_ora, durata_min
FROM lezione
WHERE pagata = FALSE AND durata_min BETWEEN 45 AND 60;


-- 4 
-- Mostra nome, cognome e data di nascita degli allievi con cognome che inizia per R o per S e nati dopo il 2010-12-31.
SELECT nome, cognome, data_nascita
FROM allievo
WHERE (cognome LIKE "S%" OR cognome LIKE "R%") AND data_nascita > "2010-12-31";


-- 5 
-- Mostra nome e cognome degli allievi con almeno una lezione a marzo 2026.
SELECT DISTINCT a.nome, a.cognome
FROM allievo a
JOIN lezione l ON l.id_allievo = a.id
WHERE l.data_ora >= "2026-03-01" AND l.data_ora < "2026-04-01";