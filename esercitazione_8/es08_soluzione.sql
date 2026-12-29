USE sqlate;

-- LIVELLO 0

-- 1. Quali tabelle ci sono?
--      rapporto_scena_crimine, patente, persona, registro_chiamate,
--      interrogatorio, circolo_socio, circolo_presenza, evento_checkin, verifica.
SHOW TABLES;

-- 2. Struttura delle tabelle.
DESCRIBE rapporto_scena_crimine;
DESCRIBE patente;
DESCRIBE persona;
DESCRIBE registro_chiamate;
DESCRIBE interrogatorio;
DESCRIBE circolo_socio;
DESCRIBE circolo_presenza;
DESCRIBE evento_checkin;
DESCRIBE verifica;

-- Schema dedotto (chiavi esterne):
--   persona.id_patente            -> patente.id
--   interrogatorio.id_persona     -> persona.id
--   circolo_socio.id_persona      -> persona.id
--   circolo_presenza.id_socio     -> circolo_socio.id
--   evento_checkin.id_persona     -> persona.id
-- Senza chiavi esterne: rapporto_scena_crimine, registro_chiamate, verifica.

-- 3. Quale tabella si collega alle persone senza chiave esterna?
--      registro_chiamate, tramite numero_chiamante = persona.telefono.
--      Verifica: i chiamanti senza corrispondenza in persona devono essere 0.
SELECT COUNT(*) AS chiamanti_senza_persona
FROM registro_chiamate r
WHERE NOT EXISTS (SELECT id FROM persona p WHERE p.telefono = r.numero_chiamante);
-- Risultato: 0 -> il collegamento telefono/numero_chiamante e' completo.


-- LIVELLO 1

-- 1. Cosa e' successo il 15/01/2026? Un omicidio anche a Tabellago e
--      un furto a SQLate: data e tipo non bastano, serve la citta'.
SELECT tipo, citta, COUNT(*) AS n
FROM rapporto_scena_crimine
WHERE data = '2026-01-15'
GROUP BY tipo, citta;

-- 2. Il rapporto giusto: omicidio a SQLate (id 123, Ernesto Borromeo).
--      Indizi: un testimone ha telefonato al 112 alle 23:14;
--      un secondo abita in Via Manzoni al civico piu' basso.
SELECT *
FROM rapporto_scena_crimine
WHERE data = '2026-01-15'
  AND tipo = 'Omicidio'
  AND citta = 'SQLate';


-- LIVELLO 2

-- 1. Primo testimone. TRAPPOLA: ora = '23:14:00' darebbe 0 righe perchè
--      la colonna TIME contiene anche i secondi (la chiamata e' alle 23:14:07).
--      Serve un intervallo.
SELECT r.id, r.ora, r.numero_chiamante, p.id AS id_persona, p.nome
FROM registro_chiamate r
JOIN persona p ON p.telefono = r.numero_chiamante
WHERE r.data = '2026-01-15'
  AND r.ora BETWEEN '23:14:00' AND '23:14:59';
-- Risultato: Bruno Galbiati (id 11113), chiamata alle 23:14:07.

-- 2. Secondo testimone: civico piu' basso di Via Manzoni.
--      La sottointerrogazione con MIN restituisce TUTTI i pari merito;
--      ORDER BY ... LIMIT 1 ne restituirebbe uno solo.
--      Nei dati il minimo (civico 2) e' unico, quindi i due metodi coincidono.
SELECT id, nome, via, civico
FROM persona
WHERE via = 'Via Manzoni'
  AND civico = (SELECT MIN(civico) FROM persona WHERE via = 'Via Manzoni');
-- Risultato: Annalisa Viganò (id 11118), civico 2.

-- 3. Gli interrogatori dei due testimoni.
SELECT p.nome, i.trascrizione
FROM interrogatorio i
JOIN persona p ON p.id = i.id_persona
WHERE p.id IN (11113, 11118);
-- Galbiati: un UOMO con la borsa del Circolo Scacchi Arrocco (solo soci ORO),
--           su un'auto con targa che inizia con SQ e finisce con 7.
-- Viganò:   ha visto l'assassino al circolo il 9 gennaio.


-- LIVELLO 3

-- 1. Incrocio di tutte le condizioni: uomo, targa SQ%7, socio Oro,
--      presente al circolo il 2026-01-09.
SELECT DISTINCT p.id, p.nome, pa.targa, s.livello
FROM persona p
JOIN patente pa          ON pa.id = p.id_patente
JOIN circolo_socio s     ON s.id_persona = p.id
JOIN circolo_presenza cp ON cp.id_socio = s.id
WHERE pa.sesso = 'M'
  AND pa.targa LIKE 'SQ%7'
  AND s.livello = 'Oro'
  AND cp.data = '2026-01-09';
-- Risultato: Ettore Vismara (id 11121), targa SQ482KK7.
-- Piste sbagliate: Gino Sormani (Oro, SQ..7 ma non al circolo il 9/1),
--                  Carla Nava (Oro, SQ..7 ma donna).

-- 2. Verifica della soluzione.
SELECT IF(SHA2(LOWER('Ettore Vismara'), 256) = hash_soluzione,
          'CASO RISOLTO', 'Pista sbagliata') AS esito
FROM verifica
WHERE livello = 1;


-- LIVELLO 4

-- 1. Interrogatorio dell'assassino.
SELECT trascrizione
FROM interrogatorio
WHERE id_persona = 11121;
-- Mandante: donna, alta tra 165 e 170 cm, capelli rossi, Fiat 500e,
-- esattamente 3 volte al Concerto d'Inverno A DICEMBRE 2025.

-- 2. Il mandante. TRAPPOLA: senza il filtro sul mese compare anche
--      Greta Boffi (3 concerti in totale, ma uno e' del 10/01/2026).
--      Nota: nei dati i capelli sono 'Rossi' (plurale) e il sesso 'F'.
SELECT p.id, p.nome, pa.altezza_cm, COUNT(*) AS concerti_dicembre
FROM persona p
JOIN patente pa       ON pa.id = p.id_patente
JOIN evento_checkin e ON e.id_persona = p.id
WHERE pa.sesso = 'F'
  AND pa.altezza_cm BETWEEN 165 AND 170
  AND pa.colore_capelli = 'Rossi'
  AND pa.marca_auto = 'Fiat'
  AND pa.modello_auto = '500e'
  AND e.nome_evento LIKE 'Concerto d%Inverno%'
  AND e.data BETWEEN '2025-12-01' AND '2025-12-31'
GROUP BY p.id, p.nome, pa.altezza_cm
HAVING COUNT(*) = 3;
-- Risultato: Ludovica Sforzini (id 11139), 167 cm, 3 concerti.

-- 3. Verifica della soluzione.
SELECT IF(SHA2(LOWER('Ludovica Sforzini'), 256) = hash_soluzione,
          'CASO RISOLTO', 'Pista sbagliata') AS esito
FROM verifica
WHERE livello = 2;


-- DOMANDE FINALI
-- 1) Tabelle non necessarie: nel nostro caso (almeno per le soluzioni proposte) sono servite tutte le tabelle; 
--    il "rumore" (furto, omicidio di Tabellago, altri eventi, interrogatori irrilevanti) simula un DB reale.
-- 3) Un hash come SHA-256 e' una funzione non invertibile: dal valore
--    hash_soluzione non si puo' "tornare indietro" al nome in chiaro.
--    Il nome pero' e' recuperabile con un attacco
--    a forza bruta: si calcola l'hash di ogni candidato possibile e lo si
--    confronta con quello memorizzato. Con pochi nomi possibili (qui 239)
--    l'attacco e' immediato, e toglierebbe il divertimento dell'indagine.