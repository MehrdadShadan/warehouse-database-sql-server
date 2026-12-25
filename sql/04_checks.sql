-- Stops with an error if something is wrong. No error means everything is fine.

USE WarehouseDemo;
GO

IF (SELECT COUNT(*) FROM movements) <> 76
BEGIN
    THROW 50001, 'Expected 76 movements. Run 01 and 02 again.', 1;
END;

IF EXISTS (
    SELECT pa.pallet_id
    FROM pallets AS pa
    JOIN movements AS m ON m.pallet_id = pa.pallet_id
    GROUP BY pa.pallet_id, pa.quantity
    HAVING pa.quantity <> SUM(CASE m.movement_type WHEN 'IN'  THEN  m.quantity
                                                   WHEN 'OUT' THEN -m.quantity
                                                   ELSE 0 END)
)
BEGIN
    THROW 50002, 'A pallet does not match its history.', 1;
END;

-- The database must refuse a second pallet in the same location.
DECLARE @refused BIT = 0;
BEGIN TRY
    INSERT INTO pallets (pallet_id, label, product_id, location_id, quantity)
    VALUES (999, 'PAL-999', 1, 1, 10);
    DELETE FROM pallets WHERE pallet_id = 999;
END TRY
BEGIN CATCH
    SET @refused = 1;
END CATCH;

IF @refused = 0
BEGIN
    THROW 50003, 'Two pallets were allowed in one location.', 1;
END;

PRINT 'All checks passed.';
GO
