/* ==========================================================
   TUR ACENTESİ OTOMASYONU - SQL SERVER SCRIPTİ
   SSMS'de New Query açıp tamamını çalıştırabilirsin (F5).
   DİKKAT: Script baştan çalıştırılırsa tablolar silinip yeniden kurulur.
   ========================================================== */

IF DB_ID(N'TurAcentesiDB') IS NULL
    CREATE DATABASE TurAcentesiDB;
GO
USE TurAcentesiDB;
GO

/* ---------- Temiz başlangıç (bağımlılık sırasına göre sil) ---------- */
IF OBJECT_ID('Table_Reservation','U') IS NOT NULL DROP TABLE Table_Reservation;
IF OBJECT_ID('Table_Tours','U')       IS NOT NULL DROP TABLE Table_Tours;
IF OBJECT_ID('Table_Customer','U')    IS NOT NULL DROP TABLE Table_Customer;
IF OBJECT_ID('Table_Admin','U')       IS NOT NULL DROP TABLE Table_Admin;
IF OBJECT_ID('Table_TourType','U')    IS NOT NULL DROP TABLE Table_TourType;
IF OBJECT_ID('Table_Transport','U')   IS NOT NULL DROP TABLE Table_Transport;
IF OBJECT_ID('Table_Regions','U')     IS NOT NULL DROP TABLE Table_Regions;
GO

/* ---------- SABİT (LOOKUP) TABLOLAR -> ComboBox'ları dolduracak ---------- */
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

/* ---------- ANA TABLOLAR ---------- */
CREATE TABLE Table_Tours (
    tour_id          INT IDENTITY(1,1) PRIMARY KEY,
    tour_name        NVARCHAR(100) NOT NULL,
    region_id        INT NOT NULL REFERENCES Table_Regions(region_id),
    transport_id     INT NOT NULL REFERENCES Table_Transport(transport_id),
    type_id          INT NOT NULL REFERENCES Table_TourType(type_id),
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

CREATE TABLE Table_Admin (
    admin_id      INT IDENTITY(1,1) PRIMARY KEY,
    username      NVARCHAR(50) NOT NULL UNIQUE,
    password_hash VARBINARY(32) NOT NULL      -- şifre düz yazı değil, hash olarak tutulur
);
GO

/* ---------- ÖRNEK VERİLER ---------- */
INSERT INTO Table_Regions (region_name) VALUES
(N'Ege'),(N'Akdeniz'),(N'Marmara'),(N'Karadeniz'),(N'İç Anadolu'),
(N'Doğu Anadolu'),(N'Güneydoğu Anadolu'),(N'Yurt Dışı');

INSERT INTO Table_Transport (transport_name) VALUES
(N'Uçak'),(N'Otobüs'),(N'Tren'),(N'Gemi');

INSERT INTO Table_TourType (type_name) VALUES
(N'Kültür'),(N'Doğa'),(N'Tatil'),(N'Macera'),(N'Gastronomi');

DECLARE @today DATE = CAST(GETDATE() AS DATE);

INSERT INTO Table_Tours
(tour_name, region_id, transport_id, type_id, price, duration_days, start_date, quota, tour_description)
VALUES
(N'Kapadokya Balon ve Kültür Turu', 5, 2, 1,  4500, 3, DATEADD(DAY, 15,@today), 30, N'Göreme, Uçhisar, vadiler ve balon turu.'),
(N'İstanbul Tarihi Yarımada',       3, 1, 1,  6200, 3, DATEADD(DAY, 20,@today), 25, N'Ayasofya, Topkapı, Boğaz turu.'),
(N'Karadeniz Yayla Turu',           4, 2, 2,  5200, 5, DATEADD(DAY, 30,@today), 35, N'Uzungöl, Ayder, Sümela.'),
(N'Bodrum - Marmaris Tatili',       1, 1, 3,  9800, 7, DATEADD(DAY, 45,@today), 20, N'Otel konaklamalı deniz tatili.'),
(N'Antalya Her Şey Dahil',          2, 1, 3, 12500, 7, DATEADD(DAY, 25,@today), 40, N'5 yıldızlı otel, her şey dahil.'),
(N'Pamukkale - Efes Turu',          1, 2, 1,  3900, 2, DATEADD(DAY, 10,@today), 45, N'Pamukkale travertenleri ve Efes Antik Kenti.'),
(N'Doğu Ekspresi Kars Turu',        6, 3, 4,  7400, 4, DATEADD(DAY, 60,@today), 18, N'Ankara-Kars tren yolculuğu, Ani Harabeleri.'),
(N'Mardin - Gaziantep Lezzet Turu', 7, 1, 5,  8600, 4, DATEADD(DAY, 35,@today), 22, N'Tarihi çarşılar ve yöresel lezzetler.'),
(N'Paris Romantik Kaçamak',         8, 1, 1, 28000, 5, DATEADD(DAY, 70,@today), 15, N'Eyfel, Louvre, Seine nehri turu.'),
(N'Akdeniz Mavi Yolculuk',          2, 4, 3, 15000, 6, DATEADD(DAY, 50,@today), 12, N'Gulet ile koy koy gezinti.');

INSERT INTO Table_Customer (customer_name, customer_surname, customer_tel, customer_mail) VALUES
(N'Ayşe', N'Yılmaz', N'05321112233', N'ayse@mail.com'),
(N'Mehmet', N'Demir', N'05334445566', N'mehmet@mail.com');

-- Admin girişi: kullanıcı adı = admin   şifre = admin123  (istediğin gibi değiştir)
INSERT INTO Table_Admin (username, password_hash)
VALUES (N'admin', HASHBYTES('SHA2_256', N'admin123'));
GO

/* ---------- VIEW: turları isimleriyle birlikte gösterir ---------- */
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

/* ==========================================================
   STORED PROCEDURE'LER (Hocanın 4 temel işlem mantığı)
   ========================================================== */

/* ---- SELECT: tüm aktif turlar ---- */
CREATE OR ALTER PROCEDURE sp_new_select_Table_Tours
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM View_Tours_Detail
    WHERE is_active = 1
    ORDER BY start_date;
END
GO

/* ---- SELECT + FİLTRE: bölge, ulaşım, tür, fiyat aralığı, arama ---- */
CREATE OR ALTER PROCEDURE sp_new_filter_Table_Tours
    @region_id      INT           = NULL,
    @transport_id   INT           = NULL,
    @type_id        INT           = NULL,
    @min_price      DECIMAL(10,2) = NULL,
    @max_price      DECIMAL(10,2) = NULL,
    @search         NVARCHAR(100) = NULL,
    @only_available BIT           = 0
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

/* ---- INSERT ---- */
CREATE OR ALTER PROCEDURE sp_new_insert_Table_Tours
    @tour_name        NVARCHAR(100),
    @region_id        INT,
    @transport_id     INT,
    @type_id          INT,
    @price            DECIMAL(10,2),
    @duration_days    INT,
    @start_date       DATE,
    @quota            INT,
    @tour_description NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Table_Tours
    (tour_name, region_id, transport_id, type_id, price, duration_days, start_date, quota, tour_description)
    VALUES
    (@tour_name, @region_id, @transport_id, @type_id, @price, @duration_days, @start_date, @quota, @tour_description);
END
GO

/* ---- UPDATE ---- */
CREATE OR ALTER PROCEDURE sp_new_update_Table_Tours
    @tour_id          INT,
    @tour_name        NVARCHAR(100),
    @region_id        INT,
    @transport_id     INT,
    @type_id          INT,
    @price            DECIMAL(10,2),
    @duration_days    INT,
    @start_date       DATE,
    @quota            INT,
    @tour_description NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Table_Tours
    SET tour_name = @tour_name, region_id = @region_id, transport_id = @transport_id,
        type_id = @type_id, price = @price, duration_days = @duration_days,
        start_date = @start_date, quota = @quota, tour_description = @tour_description
    WHERE tour_id = @tour_id;
END
GO

/* ---- DELETE: rezervasyonu olan tur silinemez (FK), onun yerine pasife alınır ---- */
CREATE OR ALTER PROCEDURE sp_new_delete_Table_Tours
    @tour_id INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Table_Reservation WHERE tour_id = @tour_id)
        UPDATE Table_Tours SET is_active = 0 WHERE tour_id = @tour_id;
    ELSE
        DELETE FROM Table_Tours WHERE tour_id = @tour_id;
END
GO

/* ---- REZERVASYON: kontenjan kontrolü + müşteri kaydı + kontenjan düşürme (tek işlem) ---- */
CREATE OR ALTER PROCEDURE sp_new_insert_Table_Reservation
    @tour_id          INT,
    @customer_name    NVARCHAR(50),
    @customer_surname NVARCHAR(50),
    @customer_tel     NVARCHAR(15),
    @customer_mail    NVARCHAR(100),
    @person_count     INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        DECLARE @price DECIMAL(10,2), @quota INT, @cid INT;

        SELECT @price = price, @quota = quota
        FROM Table_Tours WITH (UPDLOCK, HOLDLOCK)
        WHERE tour_id = @tour_id AND is_active = 1;

        IF @price IS NULL
            THROW 50001, N'Tur bulunamadı veya satışa kapalı.', 1;
        IF @quota < @person_count
            THROW 50002, N'Bu tur için yeterli kontenjan kalmadı.', 1;

        SELECT TOP 1 @cid = customer_id FROM Table_Customer WHERE customer_mail = @customer_mail;
        IF @cid IS NULL
        BEGIN
            INSERT INTO Table_Customer (customer_name, customer_surname, customer_tel, customer_mail)
            VALUES (@customer_name, @customer_surname, @customer_tel, @customer_mail);
            SET @cid = SCOPE_IDENTITY();
        END

        INSERT INTO Table_Reservation (tour_id, customer_id, person_count, total_price)
        VALUES (@tour_id, @cid, @person_count, @price * @person_count);

        UPDATE Table_Tours SET quota = quota - @person_count WHERE tour_id = @tour_id;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END
GO

/* ---- Rezervasyon listesi (admin paneli) ---- */
CREATE OR ALTER PROCEDURE sp_new_select_Table_Reservation
AS
BEGIN
    SET NOCOUNT ON;
    SELECT rs.reservation_id, t.tour_name,
           c.customer_name, c.customer_surname, c.customer_tel, c.customer_mail,
           rs.person_count, rs.total_price, rs.reservation_date
    FROM Table_Reservation rs
    JOIN Table_Tours    t ON t.tour_id     = rs.tour_id
    JOIN Table_Customer c ON c.customer_id = rs.customer_id
    ORDER BY rs.reservation_date DESC;
END
GO

/* ---- Admin girişi: 1 dönerse giriş başarılı ---- */
CREATE OR ALTER PROCEDURE sp_new_login_Admin
    @username NVARCHAR(50),
    @password NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(*) FROM Table_Admin
    WHERE username = @username
      AND password_hash = HASHBYTES('SHA2_256', @password);
END
GO

/* ---- Rapor: bölgelere göre rezervasyon / ciro ---- */
CREATE OR ALTER PROCEDURE sp_report_Region_Stats
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.region_name,
           COUNT(rs.reservation_id)           AS reservation_count,
           ISNULL(SUM(rs.person_count), 0)    AS total_persons,
           ISNULL(SUM(rs.total_price), 0)     AS total_revenue
    FROM Table_Regions r
    LEFT JOIN Table_Tours       t  ON t.region_id = r.region_id
    LEFT JOIN Table_Reservation rs ON rs.tour_id  = t.tour_id
    GROUP BY r.region_name
    ORDER BY total_revenue DESC;
END
GO

/* ---- Test için ---- */
-- EXEC sp_new_select_Table_Tours;
-- EXEC sp_new_filter_Table_Tours @transport_id = 1, @max_price = 10000;
-- EXEC sp_new_filter_Table_Tours @region_id = 2, @type_id = 3;
