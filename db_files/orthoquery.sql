CREATE DATABASE `orthoquery` COLLATE 'utf8mb4_general_ci';

CREATE TABLE `orthoquery`.`orthoquery` (
  `assoc`      int(9) NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `accession`  VARCHAR(30) COLLATE 'utf8mb4_general_ci' NULL,
  `species`    VARCHAR(40) COLLATE 'utf8mb4_general_ci' NULL,
  `orthogroup` VARCHAR(10) COLLATE 'utf8mb4_general_ci' NULL,
  `location`   text        COLLATE 'utf8mb4_general_ci' NULL,
  `sequence`   text        COLLATE 'utf8mb4_general_ci' NULL,
  `domains`    text        COLLATE 'utf8mb4_general_ci' NULL
) ENGINE='InnoDB'          COLLATE 'utf8mb4_general_ci';

CREATE TABLE `orthoquery`.`species` (
  `assoc` int(9) NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `species` text COLLATE 'utf8mb4_general_ci' NULL,
  `gene_count` int(6) NOT NULL
) ENGINE='InnoDB' COLLATE 'utf8mb4_general_ci';

CREATE TABLE `orthoquery`.`presets` (
  `assoc`        int(4) NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `preset_id`    text COLLATE 'utf8mb4_general_ci' NOT NULL,
  `preset_name`  text COLLATE 'utf8mb4_general_ci' NOT NULL,
  `species_list` text COLLATE 'utf8mb4_general_ci' NOT NULL
) ENGINE='InnoDB';