CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2),
    new_price DECIMAL(18,2),
    change_type VARCHAR(20),
    difference DECIMAL(18,2),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (medicine_id)
    REFERENCES Medicines(medicine_id)
);

BEFORE UPDATE

DELIMITER $$

CREATE TRIGGER TrackMedicinePriceChanges
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN

    -- Chặn giá mới <= 0
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Gia thuoc moi khong hop le!';
    END IF;

    -- Chỉ xử lý khi giá thực sự thay đổi
    IF NEW.price <> OLD.price THEN

        INSERT INTO Price_Changes_Log (
            medicine_id,
            old_price,
            new_price,
            change_type,
            difference
        )
        VALUES (
            OLD.medicine_id,
            OLD.price,
            NEW.price,

            CASE
                WHEN NEW.price > OLD.price
                    THEN 'TANG GIA'
                ELSE 'GIAM GIA'
            END,

            ABS(NEW.price - OLD.price)
        );

    END IF;

END$$

DELIMITER ;

UPDATE Medicines
SET price = 18000
WHERE medicine_id = 1;

UPDATE Medicines
SET stock = 300
WHERE medicine_id = 1;

UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;