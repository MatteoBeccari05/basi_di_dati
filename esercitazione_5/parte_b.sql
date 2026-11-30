USE ecommerce;

-- 1 
-- Mostra nome e pezzi venduti del prodotto più venduto (o dei prodotti, in caso di parità)
SELECT nome, SUM(quantita) AS pezzi_venduti
FROM composto 
GROUP BY nome
HAVING SUM(quantita) >= ALL (SELECT SUM(quantita) FROM composto GROUP BY nome);


-- 2
-- Mostra il valore medio di un ordine non annullato, in una sola colonna
SELECT AVG(t.importo) AS valore_medio_ordine
FROM (SELECT o.codice, SUM(p.prezzo * c.quantita) AS importo
      FROM ordine o
      JOIN composto c ON c.codice = o.codice
      JOIN prodotto p ON p.nome = c.nome
      WHERE o.status <> 'Annullato'
      GROUP BY o.codice) AS t;


-- 3
-- Mostra username e spesa totale dell&#39;utente che ha speso di più, usando WITH
WITH spesa AS (
  SELECT o.username_utente AS username,
         SUM(p.prezzo * c.quantita) AS spesa_totale
  FROM ordine o
  JOIN composto c ON c.codice = o.codice
  JOIN prodotto p ON p.nome = c.nome
  GROUP BY o.username_utente
)
SELECT username, spesa_totale
FROM spesa
WHERE spesa_totale = (SELECT MAX(spesa_totale) FROM spesa);



-- 4
-- Mostra categoria, nome e prezzo dei prodotti con prezzo sopra la media della loro categoria
SELECT cp.categoria, p.nome, p.prezzo
FROM categoria_prod cp
JOIN prodotto p ON p.nome = cp.nome
WHERE p.prezzo > (SELECT AVG(p2.prezzo)
                  FROM categoria_prod cp2
                  JOIN prodotto p2 ON p2.nome = cp2.nome
                  WHERE cp2.categoria = cp.categoria);



-- 5
-- Mostra nome, giacenza e quantità totale ordinata dei prodotti ordinati oltre la giacenza
SELECT p.nome,
       p.quantita AS giacenza,
       SUM(c.quantita) AS totale_ordinato
FROM prodotto p
JOIN composto c ON c.nome = p.nome
GROUP BY p.nome, p.quantita
HAVING SUM(c.quantita) > p.quantita;