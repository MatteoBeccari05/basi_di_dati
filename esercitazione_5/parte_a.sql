USE ecommerce;

-- 1
-- Per ogni ordine: importo totale (prezzo × quantità ordinata), numero di pezzi 
-- e numero di prodotti diversi.
SELECT codice, SUM(p.prezzo * c.quantita) AS importo_totale, SUM(c.quantita) AS pezzi, COUNT(*)
FROM composto c
JOIN prodotto p ON c.nome = p.nome
GROUP BY codice;


-- 2 
-- Mostra gli ordini con importo totale superiore a 500 euro.
SELECT c.codice, SUM(p.prezzo * c.quantita) AS importo_totale
FROM composto c
JOIN prodotto p ON c.nome = p.nome
GROUP BY codice
HAVING importo_totale > 500;


-- 3
-- Categorie con prezzo medio superiore a 100. Questa query ha un difetto: spiegala e correggi.
SELECT cp.categoria, AVG(p.prezzo)
FROM categoria_prod cp
JOIN prodotto p ON cp.nome = p.nome
GROUP BY cp.categoria
HAVING AVG(p.prezzo) > 100;


-- 4
-- Per ogni utente, il numero di ordini, anche per chi non ne ha fatti.
SELECT u.username, u.nome, u.cognome, u.email, COUNT(o.codice) AS numero_ordini
FROM utente u 
LEFT JOIN ordine o ON o.username_utente = u.username
GROUP BY username;


-- 5
-- Per ogni prodotto, i pezzi venduti, anche per i prodotti mai venduti.
SELECT p.nome, SUM(c.quantita) AS pezzi_venduti
FROM prodotto p
LEFT JOIN composto c ON c.nome = p.nome
GROUP BY p.nome;

