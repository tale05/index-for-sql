-- Tạo database demo (chạy 1 lần)
CREATE DATABASE DemoIndex;
GO

USE DemoIndex;
GO

-- Xóa bảng nếu đã có (để chạy lại từ đầu nếu cần)
IF OBJECT_ID('KhachHang', 'U') IS NOT NULL
    DROP TABLE KhachHang;
GO

-- Tạo bảng KHACHHANG
CREATE TABLE KhachHang (
    ID INT IDENTITY PRIMARY KEY,
    HoTen NVARCHAR(100),
    CMND VARCHAR(20),
    DiaChi NVARCHAR(200)
);
GO

-- Tạo 1 triệu dữ liệu (khoảng 1–2 phút)
DECLARE @i INT = 1;
WHILE @i <= 1000000
BEGIN
    INSERT INTO KhachHang (HoTen, CMND, DiaChi)
    VALUES (
        CONCAT(N'Nguyen Van ', @i),
        RIGHT('000000000' + CAST(100000000 + @i AS VARCHAR(10)), 9),
        N'123 Đường ABC, Quận ' + CAST((@i % 10 + 1) AS NVARCHAR)
    )
    SET @i = @i + 1;
END
GO

-- 📌 Bật thống kê để đo tốc độ
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- 📌 Truy vấn trước khi có index
PRINT N'▶ TRƯỚC KHI TẠO INDEX';
SELECT * FROM KhachHang WHERE CMND = '100899999';

-- 📌 Tạo chỉ mục (index)
CREATE NONCLUSTERED INDEX idx_CMND ON KhachHang(CMND);
GO

-- 📌 Truy vấn sau khi có index
PRINT N'▶ SAU KHI TẠO INDEX';
SELECT * FROM KhachHang WHERE CMND = '100899999';
