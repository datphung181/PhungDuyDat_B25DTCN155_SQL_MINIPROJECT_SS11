CREATE DATABASE social_network;
USE social_network;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) 
);

CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ,
    FOREIGN KEY (user_id) REFERENCES users(user_id) 
);


CREATE TABLE friends (
    user_id INT NOT NULL,
    friend_id INT NOT NULL,
    status ENUM('pending','accepted','rejected') DEFAULT 'pending',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(user_id, friend_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ,
    FOREIGN KEY (friend_id) REFERENCES users(user_id) ,
    CHECK (user_id != friend_id)
);


CREATE TABLE likes (
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) 
);


INSERT INTO users(username, password, email)
VALUES 
('DuongSo', 'pass123', 'Gnoudmal@example.com'),
('AnhTC', 'pass123', 'anhtc@example.com'),
('carol', 'pass123', 'carol@example.com');

INSERT INTO posts(user_id, content)
VALUES
(1, 'Nộp bài đi các em!'),
(2, 'Nhớ meeting nhé!'),
(3, 'Hôm nay chúng ta học bài 12!');

INSERT INTO likes(user_id, post_id)
VALUES
(2, 1),
(3, 1),
(1, 2);

INSERT INTO comments(post_id, user_id, content)
VALUES
(1, 2, 'Thầy Dương chất quá!'),
(2, 3, 'Thầy ơi còn cứu được không ạ!'),
(3, 1, 'Thầy ơi, meeting nhưng quên gửi link ạ :(((.');

INSERT INTO friends(user_id, friend_id, status)
VALUES
(1, 2, 'accepted'),
(1, 3, 'pending'),
(2, 3, 'accepted');


CREATE INDEX idx_post_created_at ON posts(created_at);
CREATE INDEX idx_posts_user_id ON posts(user_id);
CREATE INDEX idx_comments_post_id ON comments(post_id);
CREATE INDEX idx_likes_post_id ON likes(post_id);
CREATE INDEX idx_friends_user_id ON friends(user_id);


CREATE VIEW vw_UserInfo AS
SELECT user_id, username, email, created_at FROM users;

SELECT * FROM vw_UserInfo;


CREATE VIEW vw_PostStatistics AS
SELECT 
	p.post_id, 
	p.content, 
	u.username, 
    COUNT(DISTINCT l.user_id) AS total_like,
    COUNT(DISTINCT c.comment_id) AS total_cmt
FROM posts p
LEFT JOIN likes l ON l.post_id = p.post_id
JOIN users u ON p.user_id = u.user_id
LEFT JOIN comments c ON c.post_id = p.post_id

GROUP BY p.post_id, p.content, u.username;

SELECT * FROM vw_PostStatistics;

DELIMITER //

CREATE PROCEDURE sp_AddUser(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_email VARCHAR(100)
)
BEGIN
    IF EXISTS (SELECT 1 FROM users WHERE email = p_email) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Email da duoc su dung';
    ELSE
        INSERT INTO users(username, password, email)
        VALUES (p_username, p_password, p_email);
    END IF;
END //

DELIMITER ;


DELIMITER //

CREATE PROCEDURE sp_CreatePost(
    IN p_user_id INT,
    IN p_content TEXT,
    OUT p_post_id INT
)
BEGIN
    INSERT INTO posts(user_id, content)
    VALUES (p_user_id, p_content);

    SET p_post_id = LAST_INSERT_ID();
END //

DELIMITER ;


DELIMITER //

CREATE PROCEDURE sp_GetFriends(
    IN p_user_id INT,
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    SELECT u.username, u.email
    FROM friends f
    JOIN users u 
        ON (u.user_id = f.friend_id AND f.user_id = p_user_id)
        OR (u.user_id = f.user_id AND f.friend_id = p_user_id)
    WHERE f.status = 'accepted'
    LIMIT p_limit OFFSET p_offset;
END //

DELIMITER ;


CALL sp_AddUser('minhpro', '123456', 'minhpro@gmail.com');

SELECT * FROM users;

CALL sp_CreatePost(4, 'Xin chào mọi người, mình mới tham gia!', @new_post_id);

SELECT @new_post_id;

SELECT * FROM posts;

INSERT INTO friends(user_id, friend_id, status)
VALUES
(4, 1, 'accepted'),
(4, 2, 'accepted');

CALL sp_GetFriends(4, 10, 0);

INSERT INTO likes(user_id, post_id)
VALUES
(4, 1),
(4, 2);

INSERT INTO comments(post_id, user_id, content)
VALUES
(1, 4, 'Bài viết hay quá!'),
(2, 4, 'Meeting lúc mấy giờ vậy ạ?');

SELECT * FROM vw_UserInfo;

SELECT * FROM vw_PostStatistics;