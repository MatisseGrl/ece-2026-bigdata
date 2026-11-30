CREATE DATABASE car_rental;
USE car_rental;

CREATE TABLE agency (
    agency_id  INT PRIMARY KEY,
    name       VARCHAR(50) NOT NULL UNIQUE,
    city       VARCHAR(50) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE customer (
    customer_id   INT PRIMARY KEY,
    last_name     VARCHAR(50) NOT NULL,
    first_name    VARCHAR(50) NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    birth_date    DATE NOT NULL,
    license_date  DATE NOT NULL
) ENGINE=InnoDB;

CREATE TABLE car (
    car_id       INT PRIMARY KEY,
    plate        VARCHAR(15) NOT NULL UNIQUE,
    brand        VARCHAR(30) NOT NULL,
    daily_price  DECIMAL(8,2) NOT NULL,
    status       VARCHAR(12) NOT NULL DEFAULT 'AVAILABLE',
    agency_id    INT NOT NULL,
    CONSTRAINT chk_car_price  CHECK (daily_price >= 0),
    CONSTRAINT chk_car_status CHECK (status IN ('AVAILABLE', 'MAINTENANCE')),
    CONSTRAINT fk_car_agency  FOREIGN KEY (agency_id) REFERENCES agency(agency_id) ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE rental (
    rental_id     INT AUTO_INCREMENT PRIMARY KEY,
    customer_id   INT NOT NULL,
    car_id        INT NOT NULL,
    start_date    DATE NOT NULL,
    end_date      DATE NOT NULL,
    total_amount  DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_rental_dates   CHECK (end_date >= start_date),
    CONSTRAINT chk_rental_amount  CHECK (total_amount >= 0),
    CONSTRAINT fk_rental_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE CASCADE,
    CONSTRAINT fk_rental_car      FOREIGN KEY (car_id) REFERENCES car(car_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

INSERT INTO agency VALUES
(1, 'Paris Gare de Lyon', 'Paris'),
(2, 'Lyon Part-Dieu', 'Lyon'),
(3, 'Bordeaux Saint-Jean', 'Bordeaux');
INSERT INTO customer VALUES
(1, 'Martin', 'Lucas', 'lucas.martin@mail.com', '1995-03-12', '2014-06-20'),
(2, 'Bernard', 'Emma', 'emma.bernard@mail.com', '1990-07-25', '2009-09-01'),
(3, 'Dubois', 'Hugo', 'hugo.dubois@mail.com', '1988-11-02', '2007-05-14'),
(4, 'Petit', 'Chloe', 'chloe.petit@mail.com', '2005-01-30', '2025-06-15');
INSERT INTO car VALUES
(1, 'AB-123-CD', 'Renault', 45.00, 'AVAILABLE', 1),
(2, 'EF-456-GH', 'Peugeot', 50.00, 'AVAILABLE', 1),
(3, 'IJ-789-KL', 'Tesla', 120.00, 'AVAILABLE', 1),
(4, 'MN-012-OP', 'Toyota', 60.00, 'MAINTENANCE', 2),
(5, 'QR-345-ST', 'Citroen', 40.00, 'AVAILABLE', 2);

INSERT INTO rental VALUES
(1, 1, 1, '2026-11-28', '2026-12-03', 270.00),
(2, 2, 3, '2026-10-05', '2026-10-09', 600.00),
(3, 3, 2, '2026-11-02', '2026-11-04', 150.00),
(4, 1, 3, '2026-11-10', '2026-11-16', 840.00),
(5, 2, 1, '2026-09-01', '2026-09-02', 90.00),
(6, 3, 3, '2026-12-15', '2026-12-20', 720.00);
SELECT * FROM rental;

ALTER TABLE car ADD COLUMN fuel_type VARCHAR(20) DEFAULT 'Petrol';
ALTER TABLE car ADD CONSTRAINT chk_car_price_max CHECK (daily_price <= 500);
SELECT * FROM car;

UPDATE car SET daily_price = daily_price * 1.08 WHERE agency_id = 2;
SELECT car_id, plate, daily_price, agency_id FROM car WHERE agency_id = 2;

DELETE FROM agency WHERE agency_id = 1;

SELECT * FROM rental WHERE customer_id = 2;
DELETE FROM customer WHERE customer_id = 2;
SELECT * FROM rental WHERE customer_id = 2;

CREATE VIEW v_rentals_in_progress AS
SELECT cu.last_name, cu.first_name, c.plate, c.brand, a.city, r.start_date, r.end_date
FROM rental r
JOIN customer cu ON cu.customer_id = r.customer_id
JOIN car c ON c.car_id = r.car_id
JOIN agency a ON a.agency_id = c.agency_id
WHERE CURDATE() BETWEEN r.start_date AND r.end_date;
SELECT CURDATE();
SELECT * FROM v_rentals_in_progress;

CREATE VIEW v_agency_revenue AS
SELECT a.agency_id, a.name, COUNT(DISTINCT c.car_id) AS nb_cars,
       COALESCE(SUM(r.total_amount), 0) AS total_amount
FROM agency a
LEFT JOIN car c ON c.agency_id = a.agency_id
LEFT JOIN rental r ON r.car_id = c.car_id
GROUP BY a.agency_id, a.name;
SELECT * FROM v_agency_revenue;

SELECT c.car_id, c.plate, c.brand, a.name AS agency
FROM car c
JOIN agency a ON a.agency_id = c.agency_id
WHERE NOT EXISTS (SELECT * FROM rental r WHERE r.car_id = c.car_id);

SELECT a.agency_id, a.name, COUNT(c.car_id) AS nb_cars, ROUND(AVG(c.daily_price), 2) AS avg_daily_price
FROM agency a
LEFT JOIN car c ON c.agency_id = a.agency_id
GROUP BY a.agency_id, a.name
ORDER BY a.agency_id;

SELECT r1.car_id, r1.rental_id, r1.start_date, r1.end_date,
       r2.rental_id, r2.start_date, r2.end_date
FROM rental r1
JOIN rental r2 ON r2.car_id = r1.car_id
              AND r1.rental_id < r2.rental_id
              AND r1.start_date <= r2.end_date
              AND r2.start_date <= r1.end_date;

INSERT INTO rental (customer_id, car_id, start_date, end_date, total_amount)
VALUES (3, 1, '2026-12-01', '2026-12-05', 225.00);
SELECT r1.car_id, r1.rental_id, r1.start_date, r1.end_date,
       r2.rental_id, r2.start_date, r2.end_date
FROM rental r1
JOIN rental r2 ON r2.car_id = r1.car_id
              AND r1.rental_id < r2.rental_id
              AND r1.start_date <= r2.end_date
              AND r2.start_date <= r1.end_date;
DELETE FROM rental WHERE rental_id = 7;

SELECT cu.customer_id, cu.last_name, cu.first_name,
       SUM(DATEDIFF(r.end_date, r.start_date) + 1) AS total_days
FROM customer cu
JOIN rental r ON r.customer_id = cu.customer_id
GROUP BY cu.customer_id, cu.last_name, cu.first_name
ORDER BY total_days DESC
LIMIT 3;

DELIMITER //
CREATE PROCEDURE book_car(IN p_customer_id INT, IN p_car_id INT, IN p_start DATE, IN p_end DATE)
BEGIN
    DECLARE v_nb INT;
    SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
    START TRANSACTION;
    SELECT COUNT(*) INTO v_nb
    FROM rental
    WHERE car_id = p_car_id
      AND start_date <= p_end
      AND end_date >= p_start;
    IF v_nb = 0 THEN
        INSERT INTO rental (customer_id, car_id, start_date, end_date, total_amount)
        SELECT p_customer_id, p_car_id, p_start, p_end, (DATEDIFF(p_end, p_start) + 1) * daily_price
        FROM car WHERE car_id = p_car_id;
        COMMIT;
        SELECT 'Rental booked (COMMIT)' AS result;
    ELSE
        ROLLBACK;
        SELECT 'Car already rented on this period (ROLLBACK)' AS result;
    END IF;
END //
DELIMITER ;

CALL book_car(3, 2, '2026-12-10', '2026-12-12');
CALL book_car(1, 2, '2026-12-11', '2026-12-14');
SELECT * FROM rental WHERE car_id = 2;

DELIMITER //
CREATE PROCEDURE rent_car(IN p_customer_id INT, IN p_car_id INT, IN p_start DATE, IN p_end DATE)
BEGIN
    DECLARE v_status VARCHAR(12);
    DECLARE v_price DECIMAL(8,2);
    DECLARE v_found INT DEFAULT 1;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;
    DECLARE EXIT HANDLER FOR 1452
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown customer';

    IF p_end < p_start THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'End date is before start date';
    END IF;

    SELECT status, daily_price INTO v_status, v_price FROM car WHERE car_id = p_car_id;
    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown car';
    END IF;
    IF v_status = 'MAINTENANCE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Car is in maintenance';
    END IF;

    INSERT INTO rental (customer_id, car_id, start_date, end_date, total_amount)
    VALUES (p_customer_id, p_car_id, p_start, p_end, (DATEDIFF(p_end, p_start) + 1) * v_price);
END //
DELIMITER ;

CALL rent_car(1, 5, '2026-12-20', '2026-12-22');
SELECT * FROM rental WHERE car_id = 5;
CALL rent_car(1, 5, '2026-12-28', '2026-12-26');
CALL rent_car(1, 4, '2026-12-20', '2026-12-22');
CALL rent_car(99, 5, '2027-01-04', '2027-01-05');
CALL rent_car(1, 99, '2027-01-04', '2027-01-05');
