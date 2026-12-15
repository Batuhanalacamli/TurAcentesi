/* ==========================================================
   TUR ACENTESİ OTOMASYONU - FİNAL PROJESİ SQL SCRIPTİ
   7 İlişkili Tablo | 7 View | 28+ CRUD SP | 2 Trigger | 4 Index | 3 Özel Rapor
   ========================================================== */

IF DB_ID(N'TurAcentesiDB') IS NULL
    CREATE DATABASE TurAcentesiDB;
GO
USE TurAcentesiDB;
GO

/* ---------- 1. TEMİZ BAŞLANGIÇ ---------- */
IF OBJECT_ID('Table_Reservation','U') IS NOT NULL DROP TABLE Table_Reservation;
IF OBJECT_ID('Table_Tours','U')       IS NOT NULL DROP TABLE Table_Tours;
IF OBJECT_ID('Table_Customer','U')    IS NOT NULL DROP TABLE Table_Customer;
IF OBJECT_ID('Table_Admin','U')       IS NOT NULL DROP TABLE Table_Admin;
IF OBJECT_ID('Table_TourType','U')    IS NOT NULL DROP TABLE Table_TourType;
IF OBJECT_ID('Table_Transport','U')   IS NOT NULL DROP TABLE Table_Transport;
IF OBJECT_ID('Table_Regions','U')     IS NOT NULL DROP TABLE Table_Regions;
GO

/* ---------- 2. TABLOLAR (TÜMÜ BİRBİRİYLE İLİŞKİLİ) ---------- */
CREATE TABLE Table_Regions (
    region_id   INT IDENTITY(1,1) PRIMARY KEY,
    region_name NVARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Table_Transport (
    transport_id   INT IDENTITY(1,1) PRIMARY KEY,
    transport_name NVARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE Table_TourType (
    type_id   INT IDENTITY(1,1) PRIMARY KEY,
    type_name NVARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE Table_Admin (
    admin_id      INT IDENTITY(1,1) PRIMARY KEY,
    username      NVARCHAR(50) NOT NULL UNIQUE,
    password_hash VARBINARY(32) NOT NULL
);

CREATE TABLE Table_Tours (
    tour_id          INT IDENTITY(1,1) PRIMARY KEY,
    tour_name        NVARCHAR(100) NOT NULL,
    region_id        INT NOT NULL REFERENCES Table_Regions(region_id),
    transport_id     INT NOT NULL REFERENCES Table_Transport(transport_id),
    type_id          INT NOT NULL REFERENCES Table_TourType(type_id),
    admin_id         INT NOT NULL DEFAULT 1 REFERENCES Table_Admin(admin_id), -- Admin ilişkisi
    price            DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    duration_days    INT NOT NULL CHECK (duration_days > 0),
    start_date       DATE NOT NULL,
    quota            INT NOT NULL CHECK (quota >= 0),
    tour_description NVARCHAR(500) NULL,
    is_active        BIT NOT NULL DEFAULT 1
);

CREATE TABLE Table_Customer (
    customer_id      INT IDENTITY(1,1) PRIMARY KEY,
    customer_name    NVARCHAR(50)  NOT NULL,
    customer_surname NVARCHAR(50)  NOT NULL,
    customer_tel     NVARCHAR(15)  NOT NULL,
    customer_mail    NVARCHAR(100) NOT NULL
);

CREATE TABLE Table_Reservation (
    reservation_id   INT IDENTITY(1,1) PRIMARY KEY,
    tour_id          INT NOT NULL REFERENCES Table_Tours(tour_id),
    customer_id      INT NOT NULL REFERENCES Table_Customer(customer_id),
    person_count     INT NOT NULL CHECK (person_count > 0),
    total_price      DECIMAL(10,2) NOT NULL,
    reservation_date DATETIME NOT NULL DEFAULT GETDATE()
);
GO

/* ---------- 3. INDEXING (PERFORMANS İÇİN) ---------- */
CREATE NONCLUSTERED INDEX IX_Tours_Price_StartDate ON Table_Tours(price, start_date);
CREATE NONCLUSTERED INDEX IX_Tours_TourName        ON Table_Tours(tour_name);
CREATE NONCLUSTERED INDEX IX_Customer_Mail         ON Table_Customer(customer_mail);
CREATE NONCLUSTERED INDEX IX_Reservation_Tour_Cust ON Table_Reservation(tour_id, customer_id);
GO

/* ---------- 4. TRIGGER'LAR (OTOMATİK KONTENJAN YÖNETİMİ) ---------- */
-- Rezervasyon eklenince turun kontenjanını otomatik düşürür
CREATE OR ALTER TRIGGER trg_Reservation_AfterInsert
ON Table_Reservation
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE t
    SET t.quota = t.quota - i.person_count
    FROM Table_Tours t
    INNER JOIN inserted i ON t.tour_id = i.tour_id;
END
GO

-- Rezervasyon silinince (iptal edilince) kontenjanı tura otomatik geri ekler
CREATE OR ALTER TRIGGER trg_Reservation_AfterDelete
ON Table_Reservation
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE t
    SET t.quota = t.quota + d.person_count
    FROM Table_Tours t
    INNER JOIN deleted d ON t.tour_id = d.tour_id;
END
GO

/* ---------- 5. ÖRNEK VERİLER ---------- */
INSERT INTO Table_Regions (region_name) VALUES
(N'Ege'),(N'Akdeniz'),(N'Marmara'),(N'Karadeniz'),(N'İç Anadolu'),
(N'Doğu Anadolu'),(N'Güneydoğu Anadolu'),(N'Yurt Dışı');

INSERT INTO Table_Transport (transport_name) VALUES
(N'Uçak'),(N'Otobüs'),(N'Tren'),(N'Gemi');

INSERT INTO Table_TourType (type_name) VALUES
(N'Kültür'),(N'Doğa'),(N'Tatil'),(N'Macera'),(N'Gastronomi');

INSERT INTO Table_Admin (username, password_hash)
VALUES (N'admin', HASHBYTES('SHA2_256', N'admin123'));

DECLARE @today DATE = CAST(GETDATE() AS DATE);

INSERT INTO Table_Tours
(tour_name, region_id, transport_id, type_id, admin_id, price, duration_days, start_date, quota, tour_description)
VALUES
(N'Kapadokya Balon ve Kültür Turu', 5, 2, 1, 1,  4500, 3, DATEADD(DAY, 15,@today), 30, N'Göreme, Uçhisar, vadiler ve balon turu.'),
(N'İstanbul Tarihi Yarımada',       3, 1, 1, 1,  6200, 3, DATEADD(DAY, 20,@today), 25, N'Ayasofya, Topkapı, Boğaz turu.'),
(N'Karadeniz Yayla Turu',           4, 2, 2, 1,  5200, 5, DATEADD(DAY, 30,@today), 35, N'Uzungöl, Ayder, Sümela.'),
(N'Bodrum - Marmaris Tatili',       1, 1, 3, 1,  9800, 7, DATEADD(DAY, 45,@today), 20, N'Otel konaklamalı deniz tatili.'),
(N'Antalya Her Şey Dahil',          2, 1, 3, 1, 12500, 7, DATEADD(DAY, 25,@today), 40, N'5 yıldızlı otel, her şey dahil.'),
(N'Pamukkale - Efes Turu',          1, 2, 1, 1,  3900, 2, DATEADD(DAY, 10,@today), 45, N'Pamukkale travertenleri ve Efes Antik Kenti.'),
(N'Doğu Ekspresi Kars Turu',        6, 3, 4, 1,  7400, 4, DATEADD(DAY, 60,@today), 18, N'Ankara-Kars tren yolculuğu, Ani Harabeleri.'),
(N'Mardin - Gaziantep Lezzet Turu', 7, 1, 5, 1,  8600, 4, DATEADD(DAY, 35,@today), 22, N'Tarihi çarşılar ve yöresel lezzetler.'),
(N'Paris Romantik Kaçamak',         8, 1, 1, 1, 28000, 5, DATEADD(DAY, 70,@today), 15, N'Eyfel, Louvre, Seine nehri turu.'),
(N'Akdeniz Mavi Yolculuk',          2, 4, 3, 1, 15000, 6, DATEADD(DAY, 50,@today), 12, N'Gulet ile koy koy gezinti.');

INSERT INTO Table_Customer (customer_name, customer_surname, customer_tel, customer_mail) VALUES
(N'Ayşe', N'Yılmaz', N'05321112233', N'ayse@mail.com'),
(N'Mehmet', N'Demir', N'05334445566', N'mehmet@mail.com');

-- Örnek rezervasyonlar (Trigger kontenjanı otomatik düşürür)
INSERT INTO Table_Reservation (tour_id, customer_id, person_count, total_price) VALUES
(1, 1, 2, 9000),
(9, 2, 1, 28000);
GO

/* ---------- 6. VIEW'LAR (TÜM SELECT SORGULARI İÇİN) ---------- */
CREATE OR ALTER VIEW View_Regions AS
SELECT region_id, region_name FROM Table_Regions;
GO

CREATE OR ALTER VIEW View_Transport AS
SELECT transport_id, transport_name FROM Table_Transport;
GO

CREATE OR ALTER VIEW View_TourType AS
SELECT type_id, type_name FROM Table_TourType;
GO

CREATE OR ALTER VIEW View_Admin AS
SELECT admin_id, username FROM Table_Admin;
GO

CREATE OR ALTER VIEW View_Customer AS
SELECT customer_id, customer_name, customer_surname, customer_tel, customer_mail FROM Table_Customer;
GO

CREATE OR ALTER VIEW View_Tours_Detail AS
SELECT t.tour_id, t.tour_name,
       t.region_id,    r.region_name,
       t.transport_id, tr.transport_name,
       t.type_id,      ty.type_name,
       t.price, t.duration_days, t.start_date, t.quota,
       t.tour_description, t.is_active
FROM Table_Tours t
JOIN Table_Regions   r  ON r.region_id     = t.region_id
JOIN Table_Transport tr ON tr.transport_id = t.transport_id
JOIN Table_TourType  ty ON ty.type_id      = t.type_id;
GO

CREATE OR ALTER VIEW View_Reservation_Detail AS
SELECT rs.reservation_id, t.tour_name,
       c.customer_name, c.customer_surname, c.customer_tel, c.customer_mail,
       rs.person_count, rs.total_price, rs.reservation_date
FROM Table_Reservation rs
JOIN Table_Tours    t ON t.tour_id     = rs.tour_id
JOIN Table_Customer c ON c.customer_id = rs.customer_id;
GO

/* ==========================================================
   7. STORED PROCEDURE'LER (HER TABLO İÇİN 4 CRUD SP)
   ========================================================== */

/* ---- 1) Table_Regions (4 CRUD SP) ---- */
CREATE OR ALTER PROCEDURE sp_select_Table_Regions AS
BEGIN SET NOCOUNT ON; SELECT * FROM View_Regions ORDER BY region_name; END
GO
CREATE OR ALTER PROCEDURE sp_insert_Table_Regions @region_name NVARCHAR(50) AS
BEGIN SET NOCOUNT ON; INSERT INTO Table_Regions (region_name) VALUES (@region_name); END
GO
CREATE OR ALTER PROCEDURE sp_update_Table_Regions @region_id INT, @region_name NVARCHAR(50) AS
BEGIN SET NOCOUNT ON; UPDATE Table_Regions SET region_name = @region_name WHERE region_id = @region_id; END
GO
CREATE OR ALTER PROCEDURE sp_delete_Table_Regions @region_id INT AS
BEGIN SET NOCOUNT ON; DELETE FROM Table_Regions WHERE region_id = @region_id; END
GO

/* ---- 2) Table_Transport (4 CRUD SP) ---- */
CREATE OR ALTER PROCEDURE sp_select_Table_Transport AS
BEGIN SET NOCOUNT ON; SELECT * FROM View_Transport ORDER BY transport_name; END
GO
CREATE OR ALTER PROCEDURE sp_insert_Table_Transport @transport_name NVARCHAR(30) AS
BEGIN SET NOCOUNT ON; INSERT INTO Table_Transport (transport_name) VALUES (@transport_name); END
GO
CREATE OR ALTER PROCEDURE sp_update_Table_Transport @transport_id INT, @transport_name NVARCHAR(30) AS
BEGIN SET NOCOUNT ON; UPDATE Table_Transport SET transport_name = @transport_name WHERE transport_id = @transport_id; END
GO
CREATE OR ALTER PROCEDURE sp_delete_Table_Transport @transport_id INT AS
BEGIN SET NOCOUNT ON; DELETE FROM Table_Transport WHERE transport_id = @transport_id; END
GO

/* ---- 3) Table_TourType (4 CRUD SP) ---- */
CREATE OR ALTER PROCEDURE sp_select_Table_TourType AS
BEGIN SET NOCOUNT ON; SELECT * FROM View_TourType ORDER BY type_name; END
GO
CREATE OR ALTER PROCEDURE sp_insert_Table_TourType @type_name NVARCHAR(40) AS
BEGIN SET NOCOUNT ON; INSERT INTO Table_TourType (type_name) VALUES (@type_name); END
GO
CREATE OR ALTER PROCEDURE sp_update_Table_TourType @type_id INT, @type_name NVARCHAR(40) AS
BEGIN SET NOCOUNT ON; UPDATE Table_TourType SET type_name = @type_name WHERE type_id = @type_id; END
GO
CREATE OR ALTER PROCEDURE sp_delete_Table_TourType @type_id INT AS
BEGIN SET NOCOUNT ON; DELETE FROM Table_TourType WHERE type_id = @type_id; END
GO

/* ---- 4) Table_Admin (4 CRUD SP + Login) ---- */
CREATE OR ALTER PROCEDURE sp_select_Table_Admin AS
BEGIN SET NOCOUNT ON; SELECT * FROM View_Admin; END
GO
CREATE OR ALTER PROCEDURE sp_insert_Table_Admin @username NVARCHAR(50), @password NVARCHAR(100) AS
BEGIN SET NOCOUNT ON; INSERT INTO Table_Admin (username, password_hash) VALUES (@username, HASHBYTES('SHA2_256', @password)); END
GO
CREATE OR ALTER PROCEDURE sp_update_Table_Admin @admin_id INT, @username NVARCHAR(50), @password NVARCHAR(100) AS
BEGIN SET NOCOUNT ON; UPDATE Table_Admin SET username = @username, password_hash = HASHBYTES('SHA2_256', @password) WHERE admin_id = @admin_id; END
GO
CREATE OR ALTER PROCEDURE sp_delete_Table_Admin @admin_id INT AS
BEGIN SET NOCOUNT ON; DELETE FROM Table_Admin WHERE admin_id = @admin_id; END
GO
CREATE OR ALTER PROCEDURE sp_new_login_Admin @username NVARCHAR(50), @password NVARCHAR(100) AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(*) FROM Table_Admin WHERE username = @username AND password_hash = HASHBYTES('SHA2_256', @password);
END
GO

/* ---- 5) Table_Customer (4 CRUD SP) ---- */
CREATE OR ALTER PROCEDURE sp_select_Table_Customer AS
BEGIN SET NOCOUNT ON; SELECT * FROM View_Customer; END
GO
CREATE OR ALTER PROCEDURE sp_insert_Table_Customer @customer_name NVARCHAR(50), @customer_surname NVARCHAR(50), @customer_tel NVARCHAR(15), @customer_mail NVARCHAR(100) AS
BEGIN SET NOCOUNT ON; INSERT INTO Table_Customer (customer_name, customer_surname, customer_tel, customer_mail) VALUES (@customer_name, @customer_surname, @customer_tel, @customer_mail); END
GO
CREATE OR ALTER PROCEDURE sp_update_Table_Customer @customer_id INT, @customer_name NVARCHAR(50), @customer_surname NVARCHAR(50), @customer_tel NVARCHAR(15), @customer_mail NVARCHAR(100) AS
BEGIN SET NOCOUNT ON; UPDATE Table_Customer SET customer_name = @customer_name, customer_surname = @customer_surname, customer_tel = @customer_tel, customer_mail = @customer_mail WHERE customer_id = @customer_id; END
GO
CREATE OR ALTER PROCEDURE sp_delete_Table_Customer @customer_id INT AS
BEGIN SET NOCOUNT ON; DELETE FROM Table_Customer WHERE customer_id = @customer_id; END
GO

/* ---- 6) Table_Tours (4 CRUD SP + Filtre) ---- */
CREATE OR ALTER PROCEDURE sp_new_select_Table_Tours AS
BEGIN SET NOCOUNT ON; SELECT * FROM View_Tours_Detail WHERE is_active = 1 ORDER BY start_date; END
GO
CREATE OR ALTER PROCEDURE sp_new_filter_Table_Tours
    @region_id INT = NULL, @transport_id INT = NULL, @type_id INT = NULL,
    @min_price DECIMAL(10,2) = NULL, @max_price DECIMAL(10,2) = NULL,
    @search NVARCHAR(100) = NULL, @only_available BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM View_Tours_Detail
    WHERE is_active = 1
      AND (@region_id    IS NULL OR region_id    = @region_id)
      AND (@transport_id IS NULL OR transport_id = @transport_id)
      AND (@type_id      IS NULL OR type_id      = @type_id)
      AND (@min_price    IS NULL OR price >= @min_price)
      AND (@max_price    IS NULL OR price <= @max_price)
      AND (@search       IS NULL OR tour_name LIKE N'%' + @search + N'%')
      AND (@only_available = 0   OR quota > 0)
    ORDER BY price;
END
GO
CREATE OR ALTER PROCEDURE sp_new_insert_Table_Tours
    @tour_name NVARCHAR(100), @region_id INT, @transport_id INT, @type_id INT,
    @price DECIMAL(10,2), @duration_days INT, @start_date DATE, @quota INT, @tour_description NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Table_Tours (tour_name, region_id, transport_id, type_id, admin_id, price, duration_days, start_date, quota, tour_description)
    VALUES (@tour_name, @region_id, @transport_id, @type_id, 1, @price, @duration_days, @start_date, @quota, @tour_description);
END
GO
CREATE OR ALTER PROCEDURE sp_new_update_Table_Tours
    @tour_id INT, @tour_name NVARCHAR(100), @region_id INT, @transport_id INT, @type_id INT,
    @price DECIMAL(10,2), @duration_days INT, @start_date DATE, @quota INT, @tour_description NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Table_Tours
    SET tour_name = @tour_name, region_id = @region_id, transport_id = @transport_id, type_id = @type_id,
        price = @price, duration_days = @duration_days, start_date = @start_date, quota = @quota, tour_description = @tour_description
    WHERE tour_id = @tour_id;
END
GO
CREATE OR ALTER PROCEDURE sp_new_delete_Table_Tours @tour_id INT AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Table_Reservation WHERE tour_id = @tour_id)
        UPDATE Table_Tours SET is_active = 0 WHERE tour_id = @tour_id;
    ELSE
        DELETE FROM Table_Tours WHERE tour_id = @tour_id;
END
GO

/* ---- 7) Table_Reservation (4 CRUD SP) ---- */
CREATE OR ALTER PROCEDURE sp_new_select_Table_Reservation AS
BEGIN SET NOCOUNT ON; SELECT * FROM View_Reservation_Detail ORDER BY reservation_date DESC; END
GO
CREATE OR ALTER PROCEDURE sp_new_insert_Table_Reservation
    @tour_id INT, @customer_name NVARCHAR(50), @customer_surname NVARCHAR(50),
    @customer_tel NVARCHAR(15), @customer_mail NVARCHAR(100), @person_count INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;
        DECLARE @price DECIMAL(10,2), @quota INT, @cid INT;

        SELECT @price = price, @quota = quota FROM Table_Tours WITH (UPDLOCK, HOLDLOCK)
        WHERE tour_id = @tour_id AND is_active = 1;

        IF @price IS NULL THROW 50001, N'Tur bulunamadı veya satışa kapalı.', 1;
        IF @quota < @person_count THROW 50002, N'Bu tur için yeterli kontenjan kalmadı.', 1;

        SELECT TOP 1 @cid = customer_id FROM Table_Customer WHERE customer_mail = @customer_mail;
        IF @cid IS NULL
        BEGIN
            INSERT INTO Table_Customer (customer_name, customer_surname, customer_tel, customer_mail)
            VALUES (@customer_name, @customer_surname, @customer_tel, @customer_mail);
            SET @cid = SCOPE_IDENTITY();
        END

        -- Kontenjan düşürme işini artık trg_Reservation_AfterInsert trigger'ı otomatik yapar
        INSERT INTO Table_Reservation (tour_id, customer_id, person_count, total_price)
        VALUES (@tour_id, @cid, @person_count, @price * @person_count);

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END
GO
CREATE OR ALTER PROCEDURE sp_new_update_Table_Reservation @reservation_id INT, @person_count INT AS
BEGIN
    SET NOCOUNT ON;
    UPDATE rs
    SET rs.person_count = @person_count, rs.total_price = t.price * @person_count
    FROM Table_Reservation rs JOIN Table_Tours t ON t.tour_id = rs.tour_id
    WHERE rs.reservation_id = @reservation_id;
END
GO
CREATE OR ALTER PROCEDURE sp_new_delete_Table_Reservation @reservation_id INT AS
BEGIN
    SET NOCOUNT ON;
    -- Kontenjan iadesini trg_Reservation_AfterDelete trigger'ı otomatik yapar
    DELETE FROM Table_Reservation WHERE reservation_id = @reservation_id;
END
GO

/* ==========================================================
   8. ÖZEL SORGULAR / RAPORLAR
   ========================================================== */
-- 1) Bölgelere göre rezervasyon ve ciro raporu
CREATE OR ALTER PROCEDURE sp_report_Region_Stats AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.region_name,
           COUNT(rs.reservation_id)        AS reservation_count,
           ISNULL(SUM(rs.person_count), 0) AS total_persons,
           ISNULL(SUM(rs.total_price), 0)  AS total_revenue
    FROM Table_Regions r
    LEFT JOIN Table_Tours       t  ON t.region_id = r.region_id
    LEFT JOIN Table_Reservation rs ON rs.tour_id  = t.tour_id
    GROUP BY r.region_name
    ORDER BY total_revenue DESC;
END
GO

-- 2) En çok harcama yapan müşteriler
CREATE OR ALTER PROCEDURE sp_report_Top_Customer AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.customer_name, c.customer_surname, c.customer_mail,
           COUNT(rs.reservation_id) AS reservation_count,
           SUM(rs.person_count)     AS total_persons,
           SUM(rs.total_price)      AS total_spent
    FROM Table_Customer c
    JOIN Table_Reservation rs ON rs.customer_id = c.customer_id
    GROUP BY c.customer_name, c.customer_surname, c.customer_mail
    ORDER BY total_spent DESC;
END
GO

-- 3) En pahalı turlar (Top 5)
CREATE OR ALTER PROCEDURE sp_report_MostExpensive_Tour AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 5 tour_name, region_name, transport_name, type_name, price, duration_days, quota
    FROM View_Tours_Detail
    WHERE is_active = 1
    ORDER BY price DESC;
END
GO