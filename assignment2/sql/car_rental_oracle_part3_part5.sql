CREATE OR REPLACE TRIGGER trg_rental
BEFORE INSERT ON rental
FOR EACH ROW
DECLARE
    v_license  customer.license_date%TYPE;
    v_status   car.status%TYPE;
    v_price    car.daily_price%TYPE;
BEGIN
    SELECT license_date INTO v_license FROM customer WHERE customer_id = :NEW.customer_id;
    SELECT status, daily_price INTO v_status, v_price FROM car WHERE car_id = :NEW.car_id;

    IF MONTHS_BETWEEN(:NEW.start_date, v_license) < 24 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Rental refused: the customer has held a driving license for less than 2 years');
    END IF;

    IF v_status = 'MAINTENANCE' THEN
        RAISE_APPLICATION_ERROR(-20002, 'Rental refused: the car is in maintenance');
    END IF;

    :NEW.total_amount := (:NEW.end_date - :NEW.start_date + 1) * v_price;
END;
/

INSERT INTO rental (rental_id, customer_id, car_id, start_date, end_date)
VALUES (7, 1, 2, TO_DATE('2026-12-05','YYYY-MM-DD'), TO_DATE('2026-12-08','YYYY-MM-DD'));
COMMIT;
SELECT * FROM rental WHERE rental_id = 7;

INSERT INTO rental (rental_id, customer_id, car_id, start_date, end_date)
VALUES (8, 4, 2, TO_DATE('2026-12-10','YYYY-MM-DD'), TO_DATE('2026-12-12','YYYY-MM-DD'));

INSERT INTO rental (rental_id, customer_id, car_id, start_date, end_date)
VALUES (9, 1, 4, TO_DATE('2026-12-10','YYYY-MM-DD'), TO_DATE('2026-12-12','YYYY-MM-DD'));

CREATE OR REPLACE FUNCTION car_is_free (
    p_car_id IN car.car_id%TYPE,
    p_start  IN DATE,
    p_end    IN DATE
) RETURN NUMBER IS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM car WHERE car_id = p_car_id;
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Car ' || p_car_id || ' does not exist');
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM rental
    WHERE car_id = p_car_id
      AND start_date <= p_end
      AND end_date >= p_start;

    IF v_count = 0 THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
END;
/

SELECT car_is_free(1, TO_DATE('2026-12-01','YYYY-MM-DD'), TO_DATE('2026-12-02','YYYY-MM-DD')) AS is_free FROM dual;
SELECT car_is_free(1, TO_DATE('2026-12-10','YYYY-MM-DD'), TO_DATE('2026-12-12','YYYY-MM-DD')) AS is_free FROM dual;
SELECT car_is_free(99, TO_DATE('2026-12-10','YYYY-MM-DD'), TO_DATE('2026-12-12','YYYY-MM-DD')) AS is_free FROM dual;

CREATE OR REPLACE PROCEDURE print_agency_report (p_agency_id IN agency.agency_id%TYPE) IS
    CURSOR c_cars IS
        SELECT c.plate, c.brand, COUNT(r.rental_id), NVL(SUM(r.total_amount), 0)
        FROM car c
        LEFT JOIN rental r ON r.car_id = c.car_id
        WHERE c.agency_id = p_agency_id
        GROUP BY c.plate, c.brand
        ORDER BY c.plate;
    v_plate         car.plate%TYPE;
    v_brand         car.brand%TYPE;
    v_nb_rentals    NUMBER;
    v_total         NUMBER;
    v_agency_total  NUMBER := 0;
BEGIN
    OPEN c_cars;
    LOOP
        FETCH c_cars INTO v_plate, v_brand, v_nb_rentals, v_total;
        EXIT WHEN c_cars%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_plate || ' | ' || v_brand || ' | ' || v_nb_rentals || ' rental(s) | ' || v_total);
        v_agency_total := v_agency_total + v_total;
    END LOOP;

    IF c_cars%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Agency ' || p_agency_id || ' parks no car');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Total amount of the agency: ' || v_agency_total);
    END IF;
    CLOSE c_cars;
END;
/

SET SERVEROUTPUT ON;
EXEC print_agency_report(1);
EXEC print_agency_report(3);
