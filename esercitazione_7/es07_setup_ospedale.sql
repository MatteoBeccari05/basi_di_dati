-- Esercitazione 7 - Il medico fantasma - Script di setup
DROP DATABASE IF EXISTS ospedale;
CREATE DATABASE ospedale;
USE ospedale;

CREATE TABLE medici (
  id INT PRIMARY KEY, nome VARCHAR(40) NOT NULL, cognome VARCHAR(40) NOT NULL,
  reparto VARCHAR(40) NOT NULL, stipendio DECIMAL(8,2) NOT NULL
);
CREATE TABLE pazienti (
  id INT PRIMARY KEY, nome VARCHAR(40) NOT NULL, cognome VARCHAR(40) NOT NULL,
  codice_fiscale CHAR(16) UNIQUE
);
CREATE TABLE accessi_pronto_soccorso (
  id INT PRIMARY KEY,
  id_medico INT NULL,                 -- NULL = triage infermieristico, nessun medico registrato
  id_paziente INT NOT NULL,
  data_accesso DATETIME NOT NULL,
  urgenza ENUM('Bianco','Verde','Azzurro','Arancione','Rosso') NOT NULL,
  note VARCHAR(255),
  FOREIGN KEY (id_medico) REFERENCES medici(id),
  FOREIGN KEY (id_paziente) REFERENCES pazienti(id)
);

INSERT INTO medici VALUES
 (1,'Gregorio','Casati','Cardiologia',5200),
 (2,'Lucia','Ferraro','Pronto Soccorso',4800),
 (3,'Andrea','Moretti','Pronto Soccorso',4700),
 (4,'Chiara','Esposito','Ortopedia',5100),
 (5,'Davide','Marino','Pediatria',4600),
 (6,'Elena','Greco','Neurologia',5900),
 (7,'Vittorio','Lanza','Chirurgia',9800),
 (8,'Paola','Rinaldi','Pronto Soccorso',4700);

INSERT INTO pazienti VALUES
 (1,'Mario','Bassi','BSSMRA80A01F205X'),
 (2,'Giulia','Conte','CNTGLI92B41F205Y'),
 (3,'Luca','De Santis','DSNLCU75C12F205Z'),
 (4,'Sofia','Fontana','FNTSFO01D55F205W'),
 (5,'Matteo','Galli','GLLMTT88E20F205V'),
 (6,'Anna','Leone','LNENNA67H50F205U'),
 (7,'Pietro','Mancini','MNCPTR99L10F205T'),
 (8,'Sara','Orlando','RLNSRA03M45F205S'),
 (9,'Franco','Pellegrini','PLLFNC55P01F205R'),
 (10,'Irene','Villa','VLLRNI95R60F205Q');

INSERT INTO accessi_pronto_soccorso VALUES
 (1, 2, 1,'2026-10-02 08:15:00','Verde','Distorsione caviglia'),
 (2, 3, 2,'2026-10-05 14:30:00','Azzurro','Dolore addominale'),
 (3, 2, 3,'2026-10-07 22:10:00','Rosso','Sospetto infarto, trasferito in Cardiologia'),
 (4, 1, 3,'2026-10-08 07:45:00','Arancione','Controllo post-ricovero'),
 (5, 8, 4,'2026-10-11 16:20:00','Bianco','Certificato medico'),
 (6, 4, 5,'2026-10-12 11:05:00','Verde','Frattura polso'),
 (7, 2, 6,'2026-10-15 03:30:00','Arancione','Crisi ipertensiva'),
 (8, 5, 7,'2026-10-18 19:40:00','Verde','Febbre alta'),
 (9, 3, 8,'2026-10-21 09:00:00','Rosso','Trauma cranico da incidente stradale'),
 (10,6, 8,'2026-10-21 10:30:00','Arancione','Consulenza neurologica'),
 (11,2, 9,'2026-10-25 13:15:00','Azzurro','Vertigini'),
 (12,8,10,'2026-10-28 17:50:00','Verde','Reazione allergica lieve'),
 (13,3, 1,'2026-10-30 20:00:00','Bianco','Medicazione'),
 (14,NULL,5,'2026-10-31 23:52:00','Azzurro','Triage: paziente visitato da medico senza badge registrato'),
 (15,2, 2,'2026-11-01 02:40:00','Verde','Ferita da taglio superficiale'),
 (16,NULL,6,'2026-11-01 03:15:00','Arancione','Triage: medico riconosciuto dal paziente, indossava mantello nero e badge n. 7'),
 (17,2, 7,'2026-11-02 00:05:00','Bianco','Controllo'),
 (18,4, 9,'2026-11-03 15:25:00','Verde','Contusione ginocchio'),
 (19,1,10,'2026-11-04 08:30:00','Rosso','Aritmia'),
 (20,8, 4,'2026-11-05 12:00:00','Azzurro','Dolore toracico, negativo');
