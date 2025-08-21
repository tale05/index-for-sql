-- Tạo database demo
CREATE DATABASE DemoIndex;
GO

USE DemoIndex;
GO

-- Xóa bảng nếu có sẵn
DROP TABLE IF EXISTS DonHang, SanPham, NhanVien, KhachHang;
GO

-- KHACHHANG
CREATE TABLE KhachHang (
    ID INT IDENTITY PRIMARY KEY,
    HoTen NVARCHAR(100),
    CMND VARCHAR(20),
    DiaChi NVARCHAR(200)
);

-- SANPHAM
CREATE TABLE SanPham (
    ID INT IDENTITY PRIMARY KEY,
    TenSP NVARCHAR(100),
    DonGia DECIMAL(18, 2)
);

-- NHANVIEN
CREATE TABLE NhanVien (
    ID INT IDENTITY PRIMARY KEY,
    TenNV NVARCHAR(100),
    MaNV VARCHAR(10)
);

-- DONHANG (liên kết 3 bảng trên)
CREATE TABLE DonHang (
    ID INT IDENTITY PRIMARY KEY,
    KhachHangID INT FOREIGN KEY REFERENCES KhachHang(ID),
    SanPhamID INT FOREIGN KEY REFERENCES SanPham(ID),
    NhanVienID INT FOREIGN KEY REFERENCES NhanVien(ID),
    NgayLap DATETIME DEFAULT GETDATE()
);
GO

-- KhachHang
DECLARE @i INT = 1;
WHILE @i <= 1000000
BEGIN
    INSERT INTO KhachHang (HoTen, CMND, DiaChi)
    VALUES (
        CONCAT(N'Nguyen Van ', @i),
        RIGHT('000000000' + CAST(100000000 + @i AS VARCHAR(10)), 9),
        N'Đường ABC, Q' + CAST((@i % 10 + 1) AS NVARCHAR)
    )
    SET @i += 1;
END
GO

-- SanPham
DECLARE @i INT = 1;
SET @i = 1;
WHILE @i <= 1000000
BEGIN
    INSERT INTO SanPham (TenSP, DonGia)
    VALUES (
        CONCAT(N'Sản phẩm ', @i),
        ROUND(RAND() * 100000, 2)
    )
    SET @i += 1;
END
GO

-- NhanVien
DECLARE @i INT = 1;
SET @i = 1;
WHILE @i <= 1000000
BEGIN
    INSERT INTO NhanVien (TenNV, MaNV)
    VALUES (
        CONCAT(N'Nhân viên ', @i),
        'NV' + RIGHT('00000' + CAST(@i AS VARCHAR), 5)
    )
    SET @i += 1;
END
GO

-- DonHang
DECLARE @i INT = 1;
SET @i = 1;
WHILE @i <= 1000000
BEGIN
    INSERT INTO DonHang (KhachHangID, SanPhamID, NhanVienID)
    VALUES (
        (@i % 1000000) + 1,
        (@i % 1000000) + 1,
        (@i % 1000000) + 1
    )
    SET @i += 1;
END
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- Truy vấn WHERE CMND → Index cho CMND
CREATE NONCLUSTERED INDEX idx_KhachHang_CMND ON KhachHang(CMND);

-- Truy vấn JOIN DonHang → KhachHang
CREATE NONCLUSTERED INDEX idx_DonHang_KhachHangID ON DonHang(KhachHangID);

-- Truy vấn JOIN DonHang → SanPham
CREATE NONCLUSTERED INDEX idx_DonHang_SanPhamID ON DonHang(SanPhamID);

-- Truy vấn JOIN DonHang → NhanVien
CREATE NONCLUSTERED INDEX idx_DonHang_NhanVienID ON DonHang(NhanVienID);

-- ORDER BY NgayLap → Tăng tốc sắp xếp nếu kết quả lớn
CREATE NONCLUSTERED INDEX idx_DonHang_NgayLap ON DonHang(NgayLap DESC);

--DROP INDEX idx_KhachHang_CMND ON KhachHang;
--DROP INDEX idx_DonHang_KhachHangID ON DonHang;
--DROP INDEX idx_DonHang_SanPhamID ON DonHang;
--DROP INDEX idx_DonHang_NhanVienID ON DonHang;
--DROP INDEX idx_DonHang_NgayLap ON DonHang;

SELECT dh.ID, dh.NgayLap, kh.HoTen, sp.TenSP, sp.DonGia, kh.ID, nv.TenNV 
FROM DonHang dh
JOIN KhachHang kh ON dh.KhachHangID = kh.ID
JOIN SanPham sp ON dh.SanPhamID = sp.ID
JOIN NhanVien nv ON dh.NhanVienID = nv.ID
WHERE kh.CMND = '100899999'
ORDER BY dh.NgayLap DESC;

--Ghi chú:
--Primary key không cần index (vì nó đã sẵn có)
--Cần index cho các khóa ngoại (để join bảng nhanh hơn)
--Cần index cho điều kiện where (để tìm kiếm nhanh hơn)
--Cần index cho sắp xếp order by (để sắp xếp nhanh hơn)


---------------------------------------------------------------------------------------------------------------------------------
-- Hàm rebuild index
CREATE PROCEDURE RebuildAllIndexes
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @TableName NVARCHAR(256);
    DECLARE @SQL NVARCHAR(MAX);

    DECLARE TableCursor CURSOR FOR
        SELECT QUOTENAME(SCHEMA_NAME(t.schema_id)) + '.' + QUOTENAME(t.name)
        FROM sys.tables t
        WHERE t.is_ms_shipped = 0;
    OPEN TableCursor;
    FETCH NEXT FROM TableCursor INTO @TableName;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @SQL = 'ALTER INDEX ALL ON ' + @TableName + ' REBUILD;';
        EXEC sp_executesql @SQL;

        FETCH NEXT FROM TableCursor INTO @TableName;
    END
    CLOSE TableCursor;
    DEALLOCATE TableCursor;
END
GO
EXEC RebuildAllIndexes;