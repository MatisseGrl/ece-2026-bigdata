BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE rental CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE car CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE customer CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE agency CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

CREATE TABLE agency (
    agency_id  NUMBER PRIMARY KEY,
    name       VARCHAR2(50) NOT NULL UNIQUE,
    city       VARCHAR2(50) NOT NULL
);

CREATE TABLE customer (
    customer_id   NUMBER PRIMARY KEY,
    last_name     VARCHAR2(50) NOT NULL,
    first_name    VARCHAR2(50) NOT NULL,
    email         VARCHAR2(100) NOT NULL UNIQUE,
    birth_date    DATE NOT NULL,
    license_date  DATE NOT NULL
);

CREATE TABLE car (
    car_id       NUMBER PRIMARY KEY,
    plate        VARCHAR2(15) NOT NULL UNIQUE,
    brand        VARCHAR2(30) NOT NULL,
    daily_price  NUMBER(8,2) NOT NULL,
    status       VARCHAR2(12) DEFAULT 'AVAILABLE' NOT NULL,
    agency_id    NUMBER NOT NULL,
    CONSTRAINT chk_car_price  CHECK (daily_price >= 0),
    CONSTRAINT chk_car_status CHECK (status IN ('AVAILABLE', 'MAINTENANCE')),
    CONSTRAINT fk_car_agency  FOREIGN KEY (agency_id) REFERENCES agency(agency_id)
);

CREATE TABLE rental (
    rental_id     NUMBER PRIMARY KEY,
    customer_id   NUMBER NOT NULL,
    car_id        NUMBER NOT NULL,
    start_date    DATE NOT NULL,
    end_date      DATE NOT NULL,
    total_amount  NUMBER(10,2) NOT NULL,
    CONSTRAINT chk_rental_dates   CHECK (end_date >= start_date),
    CONSTRAINT chk_rental_amount  CHECK (total_amount >= 0),
    CONSTRAINT fk_rental_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE CASCADE,
    CONSTRAINT fk_rental_car      FOREIGN KEY (car_id) REFERENCES car(car_id)
);

INSERT ALL
    INTO agency VALUES (1, 'Paris Gare de Lyon', 'Paris')
    INTO agency VALUES (2, 'Lyon Part-Dieu', 'Lyon')
    INTO agency VALUES (3, 'Bordeaux Saint-Jean', 'Bordeaux')
SELECT * FROM dual;

INSERT ALL
    INTO customer VALUES (1, 'Martin', 'Lucas', 'lucas.martin@mail.com', TO_DATE('1995-03-12','YYYY-MM-DD'), TO_DATE('2014-06-20','YYYY-MM-DD'))
    INTO customer VALUES (2, 'Bernard', 'Emma', 'emma.bernard@mail.com', TO_DATE('1990-07-25','YYYY-MM-DD'), TO_DATE('2009-09-01','YYYY-MM-DD'))
    INTO customer VALUES (3, 'Dubois', 'Hugo', 'hugo.dubois@mail.com', TO_DATE('1988-11-02','YYYY-MM-DD'), TO_DATE('2007-05-14','YYYY-MM-DD'))
    INTO customer VALUES (4, 'Petit', 'Chloe', 'chloe.petit@mail.com', TO_DATE('2005-01-30','YYYY-MM-DD'), TO_DATE('2025-06-15','YYYY-MM-DD'))
SELECT * FROM dual;

INSERT ALL
    INTO car VALUES (1, 'AB-123-CD', 'Renault', 45, 'AVAILABLE', 1)
    INTO car VALUES (2, 'EF-456-GH', 'Peugeot', 50, 'AVAILABLE', 1)
    INTO car VALUES (3, 'IJ-789-KL', 'Tesla', 120, 'AVAILABLE', 1)
    INTO car VALUES (4, 'MN-012-OP', 'Toyota', 60, 'MAINTENANCE', 2)
    INTO car VALUES (5, 'QR-345-ST', 'Citroen', 40, 'AVAILABLE', 2)
SELECT * FROM dual;

INSERT ALL
    INTO rental VALUES (1, 1, 1, TO_DATE('2026-11-28','YYYY-MM-DD'), TO_DATE('2026-12-03','YYYY-MM-DD'), 270)
    INTO rental VALUES (2, 2, 3, TO_DATE('2026-10-05','YYYY-MM-DD'), TO_DATE('2026-10-09','YYYY-MM-DD'), 600)
    INTO rental VALUES (3, 3, 2, TO_DATE('2026-11-02','YYYY-MM-DD'), TO_DATE('2026-11-04','YYYY-MM-DD'), 150)
    INTO rental VALUES (4, 1, 3, TO_DATE('2026-11-10','YYYY-MM-DD'), TO_DATE('2026-11-16','YYYY-MM-DD'), 840)
    INTO rental VALUES (5, 2, 1, TO_DATE('2026-09-01','YYYY-MM-DD'), TO_DATE('2026-09-02','YYYY-MM-DD'), 90)
    INTO rental VALUES (6, 3, 3, TO_DATE('2026-12-15','YYYY-MM-DD'), TO_DATE('2026-12-20','YYYY-MM-DD'), 720)
SELECT * FROM dual;

COMMIT;
