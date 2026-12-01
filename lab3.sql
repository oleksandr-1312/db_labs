CREATE DATABASE IF NOT EXISTS spotify_lab3;
USE spotify_lab3;

DROP TABLE IF EXISTS current_listening;
DROP TABLE IF EXISTS playlist_songs;
DROP TABLE IF EXISTS song_artists;
DROP TABLE IF EXISTS playlists;
DROP TABLE IF EXISTS songs;
DROP TABLE IF EXISTS albums;
DROP TABLE IF EXISTS artists;
DROP TABLE IF EXISTS labels;
DROP TABLE IF EXISTS genres;
DROP TABLE IF EXISTS users;

-- 3. СТВОРЕННЯ ТАБЛИЦЬ
CREATE TABLE genres (
    genre_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL
) ENGINE = INNODB;

CREATE TABLE labels (
    label_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(50),
    founded_year INT
) ENGINE = INNODB;

CREATE TABLE users (
    idusers INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    registration_date DATE NOT NULL
) ENGINE = INNODB;

CREATE TABLE artists (
    artist_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    labels_label_id INT NOT NULL
) ENGINE = INNODB; -- рушій зберігання даних у MySQL

CREATE TABLE albums (
    album_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    release_date DATE,
    artists_artist_id INT NOT NULL
) ENGINE = INNODB;

CREATE TABLE songs (
    song_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    duration_seconds INT NOT NULL,
    albums_album_id INT NOT NULL,
    genres_genre_id INT NOT NULL
) ENGINE = INNODB;

CREATE TABLE song_artists (
    songs_song_id INT NOT NULL,
    artists_artist_id INT NOT NULL,
    PRIMARY KEY (songs_song_id, artists_artist_id)
) ENGINE = INNODB;

CREATE TABLE playlists (
    idplaylists INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    users_idusers INT NOT NULL
) ENGINE = INNODB;

CREATE TABLE playlist_songs (
    playlists_idplaylists INT NOT NULL,
    songs_song_id INT NOT NULL,
    PRIMARY KEY (playlists_idplaylists, songs_song_id)
) ENGINE = INNODB;

CREATE TABLE current_listening (
    listen_id INT AUTO_INCREMENT PRIMARY KEY,
    started_at DATETIME NOT NULL,
    users_idusers INT NOT NULL,
    songs_song_id INT NOT NULL
) ENGINE = INNODB;

-- 4. ДОДАВАВАННЯ(FOREIGN KEYS)
ALTER TABLE artists
    ADD CONSTRAINT fk_artists_labels FOREIGN KEY (labels_label_id) REFERENCES labels (label_id);

ALTER TABLE albums
    ADD CONSTRAINT fk_albums_artists FOREIGN KEY (artists_artist_id) REFERENCES artists (artist_id);

ALTER TABLE songs
    ADD CONSTRAINT fk_songs_albums FOREIGN KEY (albums_album_id) REFERENCES albums (album_id),
    ADD CONSTRAINT fk_songs_genres FOREIGN KEY (genres_genre_id) REFERENCES genres (genre_id);

ALTER TABLE song_artists
    ADD CONSTRAINT fk_sa_songs FOREIGN KEY (songs_song_id) REFERENCES songs (song_id),
    ADD CONSTRAINT fk_sa_artists FOREIGN KEY (artists_artist_id) REFERENCES artists (artist_id);

ALTER TABLE playlists
    ADD CONSTRAINT fk_playlists_users FOREIGN KEY (users_idusers) REFERENCES users (idusers);

ALTER TABLE playlist_songs
    ADD CONSTRAINT fk_ps_playlists FOREIGN KEY (playlists_idplaylists) REFERENCES playlists (idplaylists),
    ADD CONSTRAINT fk_ps_songs FOREIGN KEY (songs_song_id) REFERENCES songs (song_id);

ALTER TABLE current_listening
    ADD CONSTRAINT fk_cl_users FOREIGN KEY (users_idusers) REFERENCES users (idusers),
    ADD CONSTRAINT fk_cl_songs FOREIGN KEY (songs_song_id) REFERENCES songs (song_id);

-- 5. ДОДАТКОВІ ІНДЕКСИ
CREATE INDEX idx_song_title ON songs(title);
CREATE INDEX idx_user_email ON users(email);

-- 6. НАПОВНЕННЯ БАЗИ ДАНИМИ
INSERT INTO genres (name) VALUES 
('Pop'), ('Rock'), ('Hip-Hop'), ('Electronic'), ('Jazz'), 
('Classical'), ('R&B'), ('Metal'), ('Indie'), ('Blues');

INSERT INTO labels (name, country, founded_year) VALUES 
('Universal', 'USA', 1934), ('Sony', 'USA', 1929), ('Warner', 'USA', 1958), 
('Columbia', 'USA', 1889), ('Def Jam', 'USA', 1984), ('Atlantic', 'USA', 1947), 
('RCA', 'USA', 1901), ('Epic', 'USA', 1953), ('Interscope', 'USA', 1990), ('Republic', 'USA', 1995);

INSERT INTO users (username, email, registration_date) VALUES 
('alex', 'alex@mail.com', '2026-01-15'), ('maria', 'maria@mail.com', '2026-02-20'), 
('john', 'john@mail.com', '2026-03-05'), ('anna', 'anna@mail.com', '2026-04-10'), 
('ivan', 'ivan@mail.com', '2026-05-25'), ('olena', 'olena@mail.com', '2026-06-11'), 
('dmytro', 'dmytro@mail.com', '2026-07-22'), ('kate', 'kate@mail.com', '2026-08-30'), 
('max', 'max@mail.com', '2026-09-14'), ('sofia', 'sofia@mail.com', '2026-10-01');

INSERT INTO artists (name, labels_label_id) VALUES 
('The Weeknd', 10), ('Dua Lipa', 3), ('Imagine Dragons', 9), 
('Daft Punk', 4), ('Kendrick Lamar', 9), ('Coldplay', 3), 
('Adele', 4), ('Eminem', 9), ('Arctic Monkeys', 1), ('Queen', 1);

INSERT INTO albums (title, release_date, artists_artist_id) VALUES 
('After Hours', '2020-03-20', 1), ('Future Nostalgia', '2020-03-27', 2), 
('Night Visions', '2012-09-04', 3), ('Discovery', '2001-03-12', 4), 
('DAMN.', '2017-04-14', 5), ('Parachutes', '2000-07-10', 6), 
('21', '2011-01-24', 7), ('The Eminem Show', '2002-05-26', 8), 
('AM', '2013-09-09', 9), ('A Night at the Opera', '1975-11-21', 10);

INSERT INTO songs (title, duration_seconds, albums_album_id, genres_genre_id) VALUES 
('Blinding Lights', 200, 1, 1), ('Levitating', 203, 2, 1), 
('Radioactive', 186, 3, 2), ('Harder, Better', 224, 4, 4), 
('HUMBLE.', 177, 5, 3), ('Yellow', 269, 6, 2), 
('Rolling in the Deep', 228, 7, 1), ('Without Me', 290, 8, 3), 
('Do I Wanna Know?', 272, 9, 9), ('Bohemian Rhapsody', 354, 10, 2);

INSERT INTO song_artists (songs_song_id, artists_artist_id) VALUES 
(1, 1), (2, 2), (3, 3), (4, 4), (5, 5), (6, 6), (7, 7), (8, 8), (9, 9), (10, 10);

INSERT INTO playlists (name, users_idusers) VALUES 
('Workout', 1), ('Chill', 2), ('Rock Classics', 3), ('Party', 4), 
('Focus', 5), ('Morning Vibes', 6), ('Road Trip', 7), 
('Coding Music', 8), ('Sleep', 9), ('Favorites', 10);

INSERT INTO playlist_songs (playlists_idplaylists, songs_song_id) VALUES 
(1, 1), (1, 5), (2, 2), (3, 3), (3, 10), (4, 1), (4, 2), (5, 4), (6, 6), (7, 9);

INSERT INTO current_listening (started_at, users_idusers, songs_song_id) VALUES 
('2026-10-01 10:00:00', 1, 1), ('2026-10-01 10:15:00', 2, 2), 
('2026-10-01 10:30:00', 3, 3), ('2026-10-01 10:45:00', 4, 4), 
('2026-10-01 11:00:00', 5, 5), ('2026-10-01 11:15:00', 6, 6), 
('2026-10-01 11:30:00', 7, 7), ('2026-10-01 11:45:00', 8, 8), 
('2026-10-01 12:00:00', 9, 9), ('2026-10-01 12:15:00', 10, 10);