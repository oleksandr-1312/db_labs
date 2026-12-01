USE spotify_lab3;

DROP TABLE IF EXISTS user_reviews;
CREATE TABLE user_reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    review_text VARCHAR(255) NOT NULL,
    rating INT NOT NULL
) ENGINE = InnoDB;

DROP TRIGGER IF EXISTS trg_reviews_before_insert;
DROP TRIGGER IF EXISTS trg_reviews_before_update;
DROP TRIGGER IF EXISTS trg_users_before_delete_reviews;

DELIMITER //

CREATE TRIGGER trg_reviews_before_insert
BEFORE INSERT ON user_reviews
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM users WHERE idusers = NEW.user_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Помилка цілісності: користувача з таким user_id не існує!';
    END IF;
END //

CREATE TRIGGER trg_reviews_before_update
BEFORE UPDATE ON user_reviews
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM users WHERE idusers = NEW.user_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Помилка цілісності: користувача з таким user_id не існує!';
    END IF;
END //

CREATE TRIGGER trg_users_before_delete_reviews
BEFORE DELETE ON users
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM user_reviews WHERE user_id = OLD.idusers) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Помилка цілісності: неможливо видалити користувача, у якого є відгуки!';
    END IF;
END //

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_insert_genre;

DELIMITER //
CREATE PROCEDURE sp_insert_genre(IN p_name VARCHAR(50))
BEGIN
    INSERT INTO genres (name) VALUES (p_name);
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_add_song_to_playlist;

DELIMITER //
CREATE PROCEDURE sp_add_song_to_playlist(
    IN p_playlist_name VARCHAR(100),
    IN p_song_title VARCHAR(100)
)
BEGIN
    DECLARE v_playlist_id INT;
    DECLARE v_song_id INT;

    SELECT idplaylists INTO v_playlist_id FROM playlists WHERE name = p_playlist_name LIMIT 1;
    SELECT song_id INTO v_song_id FROM songs WHERE title = p_song_title LIMIT 1;

    IF v_playlist_id IS NULL OR v_song_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Плейлист або пісню з такою назвою не знайдено!';
    ELSE
        INSERT IGNORE INTO playlist_songs (playlists_idplaylists, songs_song_id)
        VALUES (v_playlist_id, v_song_id);
    END IF;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_insert_10_genres;

DELIMITER //
CREATE PROCEDURE sp_insert_10_genres()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 10 DO
        INSERT IGNORE INTO genres (name) VALUES (CONCAT('Noname', i));
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

DROP FUNCTION IF EXISTS fn_get_avg_song_duration;
DROP PROCEDURE IF EXISTS sp_show_avg_song_duration;

DELIMITER //
CREATE FUNCTION fn_get_avg_song_duration()
RETURNS DECIMAL(10, 2)
READS SQL DATA
BEGIN
    DECLARE v_avg DECIMAL(10, 2);
    SELECT AVG(duration_seconds) INTO v_avg FROM songs;
    RETURN v_avg;
END //

CREATE PROCEDURE sp_show_avg_song_duration()
BEGIN
    SELECT fn_get_avg_song_duration() AS avg_song_duration;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_split_genres_cursor;

DELIMITER //
CREATE PROCEDURE sp_split_genres_cursor()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_id INT;
    DECLARE v_name VARCHAR(50);
    DECLARE v_ts VARCHAR(20);
    DECLARE v_tbl1 VARCHAR(64);
    DECLARE v_tbl2 VARCHAR(64);

    DECLARE cur CURSOR FOR SELECT genre_id, name FROM genres;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    SET v_ts = DATE_FORMAT(NOW(), '%Y%m%d_%H%i%s');
    SET v_tbl1 = CONCAT('genres_part1_', v_ts);
    SET v_tbl2 = CONCAT('genres_part2_', v_ts);

    SET @sql1 = CONCAT('CREATE TABLE ', v_tbl1, ' LIKE genres');
    PREPARE stmt1 FROM @sql1;
    EXECUTE stmt1;
    DEALLOCATE PREPARE stmt1;

    SET @sql2 = CONCAT('CREATE TABLE ', v_tbl2, ' LIKE genres');
    PREPARE stmt2 FROM @sql2;
    EXECUTE stmt2;
    DEALLOCATE PREPARE stmt2;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_id, v_name;
        IF done THEN
            LEAVE read_loop;
        END IF;

        IF RAND() < 0.5 THEN
            SET @ins = CONCAT('INSERT INTO ', v_tbl1, ' (genre_id, name) VALUES (?, ?)');
        ELSE
            SET @ins = CONCAT('INSERT INTO ', v_tbl2, ' (genre_id, name) VALUES (?, ?)');
        END IF;

        SET @p_id = v_id;
        SET @p_name = v_name;
        PREPARE stmt_ins FROM @ins;
        EXECUTE stmt_ins USING @p_id, @p_name;
        DEALLOCATE PREPARE stmt_ins;
    END LOOP;
    CLOSE cur;

    SELECT v_tbl1 AS created_table_1, v_tbl2 AS created_table_2;
END //
DELIMITER ;

DROP TABLE IF EXISTS deleted_genres_log;
CREATE TABLE deleted_genres_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    deleted_genre_id INT,
    deleted_name VARCHAR(50),
    deleted_at DATETIME
) ENGINE = InnoDB;

DROP TRIGGER IF EXISTS trg_genres_no_double_zero;
DROP TRIGGER IF EXISTS trg_labels_forbid_delete;
DROP TRIGGER IF EXISTS trg_genres_log_delete;

DELIMITER //

CREATE TRIGGER trg_genres_no_double_zero
BEFORE INSERT ON genres
FOR EACH ROW
BEGIN
    IF NEW.name LIKE '%00' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Назва жанру не може закінчуватися двома нулями (00)!';
    END IF;
END //

CREATE TRIGGER trg_labels_forbid_delete
BEFORE DELETE ON labels
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Видалення записів із таблиці labels заборонено!';
END //

CREATE TRIGGER trg_genres_log_delete
AFTER DELETE ON genres
FOR EACH ROW
BEGIN
    INSERT INTO deleted_genres_log (deleted_genre_id, deleted_name, deleted_at)
    VALUES (OLD.genre_id, OLD.name, NOW());
END //

DELIMITER ;