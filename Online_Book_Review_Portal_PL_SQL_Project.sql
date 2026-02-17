
-- Online Book Review Portal using PL/SQL

-- Step 1: Create Tables
CREATE TABLE Users (
    user_id NUMBER PRIMARY KEY,
    username VARCHAR2(50) UNIQUE NOT NULL,
    email VARCHAR2(100) UNIQUE NOT NULL,
    password VARCHAR2(100) NOT NULL
);

CREATE TABLE Books (
    book_id NUMBER PRIMARY KEY,
    title VARCHAR2(255) NOT NULL,
    author VARCHAR2(100),
    genre VARCHAR2(50),
    publication_year NUMBER
);

CREATE TABLE Reviews (
    review_id NUMBER PRIMARY KEY,
    user_id NUMBER REFERENCES Users(user_id),
    book_id NUMBER REFERENCES Books(book_id),
    rating NUMBER CHECK (rating BETWEEN 1 AND 5),
    review_text CLOB,
    review_date DATE DEFAULT SYSDATE
);

-- Step 2: Create Sequences
CREATE SEQUENCE user_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE book_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE review_seq START WITH 1 INCREMENT BY 1;

-- Step 3: Insert Sample Data
INSERT INTO Users VALUES (user_seq.NEXTVAL, 'ahmad', 'ahmad@mail.com', '1234');
INSERT INTO Users VALUES (user_seq.NEXTVAL, 'ali', 'ali@mail.com', 'abcd');

INSERT INTO Books VALUES (book_seq.NEXTVAL, 'The Alchemist', 'Paulo Coelho', 'Fiction', 1988);
INSERT INTO Books VALUES (book_seq.NEXTVAL, 'Atomic Habits', 'James Clear', 'Self-help', 2018);
INSERT INTO Books VALUES (book_seq.NEXTVAL, '1984', 'George Orwell', 'Dystopian', 1949);

-- Step 4: Create Procedure
CREATE OR REPLACE PROCEDURE Add_Review (
    p_user_id IN NUMBER,
    p_book_id IN NUMBER,
    p_rating IN NUMBER,
    p_review_text IN CLOB
) AS
BEGIN
    INSERT INTO Reviews (review_id, user_id, book_id, rating, review_text)
    VALUES (review_seq.NEXTVAL, p_user_id, p_book_id, p_rating, p_review_text);
    COMMIT;
END;
/

-- Step 5: Create Trigger
CREATE OR REPLACE TRIGGER no_duplicate_review
BEFORE INSERT ON Reviews
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM Reviews
    WHERE user_id = :NEW.user_id AND book_id = :NEW.book_id;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Already reviewed this book.');
    END IF;
END;
/

-- Step 6: Call Procedure
BEGIN
    Add_Review(1, 1, 5, 'Inspirational and deep.');
    Add_Review(2, 1, 4, 'Very good read!');
    Add_Review(1, 2, 4, 'Helpful tips.');
    Add_Review(2, 3, 5, 'A classic, must-read.');
END;
/

-- Step 7: Analytics Queries
-- Average Rating per Book
SELECT b.title, ROUND(AVG(r.rating), 2) AS avg_rating
FROM Books b
JOIN Reviews r ON b.book_id = r.book_id
GROUP BY b.title;

-- Top Rated Books
SELECT b.title, COUNT(r.review_id) AS total_reviews, AVG(r.rating) AS avg_rating
FROM Books b
JOIN Reviews r ON b.book_id = r.book_id
GROUP BY b.title
HAVING COUNT(r.review_id) >= 2
ORDER BY avg_rating DESC;
