-- MySQL Workbench Forward Engineering

SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- -----------------------------------------------------
-- Schema mydb
-- -----------------------------------------------------
DROP SCHEMA IF EXISTS `mydb` ;

-- -----------------------------------------------------
-- Schema mydb
-- -----------------------------------------------------
CREATE SCHEMA IF NOT EXISTS `mydb` DEFAULT CHARACTER SET utf8 ;
USE `mydb` ;

-- -----------------------------------------------------
-- Table `mydb`.`users`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`users` (
  `idusers` INT NOT NULL AUTO_INCREMENT,
  `username` VARCHAR(50) NOT NULL,
  `email` VARCHAR(100) NOT NULL,
  `registration_date` DATE NOT NULL,
  PRIMARY KEY (`idusers`),
  UNIQUE INDEX `email_UNIQUE` (`email` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `mydb`.`labels`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`labels` (
  `label_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `country` VARCHAR(50) NULL,
  `founded_year` INT NULL,
  PRIMARY KEY (`label_id`),
  UNIQUE INDEX `name_UNIQUE` (`name` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `mydb`.`artists`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`artists` (
  `artist_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `labels_label_id` INT NOT NULL,
  PRIMARY KEY (`artist_id`),
  UNIQUE INDEX `name_UNIQUE` (`name` ASC) VISIBLE,
  INDEX `fk_artists_labels_idx` (`labels_label_id` ASC) VISIBLE,
  CONSTRAINT `fk_artists_labels`
    FOREIGN KEY (`labels_label_id`)
    REFERENCES `mydb`.`labels` (`label_id`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `mydb`.`genres`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`genres` (
  `genre_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`genre_id`),
  UNIQUE INDEX `name_UNIQUE` (`name` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `mydb`.`albums`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`albums` (
  `album_id` INT NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(100) NOT NULL,
  `release_date` DATE NULL,
  `artists_artist_id` INT NOT NULL,
  PRIMARY KEY (`album_id`),
  INDEX `fk_albums_artists1_idx` (`artists_artist_id` ASC) VISIBLE,
  CONSTRAINT `fk_albums_artists1`
    FOREIGN KEY (`artists_artist_id`)
    REFERENCES `mydb`.`artists` (`artist_id`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `mydb`.`songs`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`songs` (
  `song_id` INT NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(100) NOT NULL,
  `duration_seconds` INT NOT NULL,
  `albums_album_id` INT NOT NULL,
  `genres_genre_id` INT NOT NULL,
  PRIMARY KEY (`song_id`),
  INDEX `fk_songs_albums1_idx` (`albums_album_id` ASC) VISIBLE,
  INDEX `fk_songs_genres1_idx` (`genres_genre_id` ASC) VISIBLE,
  CONSTRAINT `fk_songs_albums1`
    FOREIGN KEY (`albums_album_id`)
    REFERENCES `mydb`.`albums` (`album_id`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_songs_genres1`
    FOREIGN KEY (`genres_genre_id`)
    REFERENCES `mydb`.`genres` (`genre_id`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `mydb`.`playlists`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`playlists` (
  `idplaylists` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `users_idusers` INT NOT NULL,
  PRIMARY KEY (`idplaylists`),
  INDEX `fk_playlists_users1_idx` (`users_idusers` ASC) VISIBLE,
  CONSTRAINT `fk_playlists_users1`
    FOREIGN KEY (`users_idusers`)
    REFERENCES `mydb`.`users` (`idusers`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `mydb`.`playlist_songs`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`playlist_songs` (
  `playlists_idplaylists` INT NOT NULL,
  `songs_song_id` INT NOT NULL,
  PRIMARY KEY (`playlists_idplaylists`, `songs_song_id`),
  INDEX `fk_playlists_has_songs_songs1_idx` (`songs_song_id` ASC) VISIBLE,
  INDEX `fk_playlists_has_songs_playlists1_idx` (`playlists_idplaylists` ASC) VISIBLE,
  CONSTRAINT `fk_playlists_has_songs_playlists1`
    FOREIGN KEY (`playlists_idplaylists`)
    REFERENCES `mydb`.`playlists` (`idplaylists`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_playlists_has_songs_songs1`
    FOREIGN KEY (`songs_song_id`)
    REFERENCES `mydb`.`songs` (`song_id`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `mydb`.`song_artists`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`song_artists` (
  `songs_song_id` INT NOT NULL,
  `artists_artist_id` INT NOT NULL,
  PRIMARY KEY (`songs_song_id`, `artists_artist_id`),
  INDEX `fk_songs_has_artists_artists1_idx` (`artists_artist_id` ASC) VISIBLE,
  INDEX `fk_songs_has_artists_songs1_idx` (`songs_song_id` ASC) VISIBLE,
  CONSTRAINT `fk_songs_has_artists_songs1`
    FOREIGN KEY (`songs_song_id`)
    REFERENCES `mydb`.`songs` (`song_id`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_songs_has_artists_artists1`
    FOREIGN KEY (`artists_artist_id`)
    REFERENCES `mydb`.`artists` (`artist_id`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `mydb`.`current_listening`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`current_listening` (
  `listen_id` INT NOT NULL AUTO_INCREMENT,
  `started_at` DATETIME NOT NULL,
  `users_idusers` INT NOT NULL,
  PRIMARY KEY (`listen_id`),
  INDEX `fk_current_listening_users1_idx` (`users_idusers` ASC) VISIBLE,
  CONSTRAINT `fk_current_listening_users1`
    FOREIGN KEY (`users_idusers`)
    REFERENCES `mydb`.`users` (`idusers`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS;
