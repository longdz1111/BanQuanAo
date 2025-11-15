-- Tạo database
CREATE DATABASE CuaHangBanAo;
GO

USE CuaHangBanAo;
GO

-- 1. Bảng Vai Trò (đã bỏ MoTa và TrangThai)
CREATE TABLE VaiTro (
    VaiTroID INT PRIMARY KEY IDENTITY(1,1),
    TenVaiTro NVARCHAR(50) NOT NULL
);
GO

-- 2. Bảng Nhân Viên
CREATE TABLE NhanVien (
    NhanVienID INT PRIMARY KEY IDENTITY(1,1),
    TenNV NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15) NOT NULL,
    Email VARCHAR(100),
    DiaChi NVARCHAR(255),
    TrangThai BIT DEFAULT 1
);
GO

-- 3. Bảng Tài Khoản
CREATE TABLE TaiKhoan (
    TaiKhoanID INT PRIMARY KEY IDENTITY(1,1),
    TenDangNhap VARCHAR(50) UNIQUE NOT NULL,
    MatKhau VARCHAR(255) NOT NULL,
    NhanVienID INT NOT NULL,
    VaiTroID INT NOT NULL,
    TrangThai BIT DEFAULT 1,
    FOREIGN KEY (NhanVienID) REFERENCES NhanVien(NhanVienID),
    FOREIGN KEY (VaiTroID) REFERENCES VaiTro(VaiTroID)
);
GO

-- 4. Bảng Thương Hiệu (đã bỏ Logo, QuocGia, TrangThai)
CREATE TABLE ThuongHieu (
    ThuongHieuID INT PRIMARY KEY IDENTITY(1,1),
    TenThuongHieu NVARCHAR(100) NOT NULL
);
GO

-- 5. Bảng Chất Liệu (đã bỏ MoTa, TrangThai)
CREATE TABLE ChatLieu (
    ChatLieuID INT PRIMARY KEY IDENTITY(1,1),
    TenChatLieu NVARCHAR(100) NOT NULL
);
GO

-- 6. Bảng Loại Áo (đã bỏ MoTa, TrangThai)
CREATE TABLE LoaiAo (
    LoaiAoID INT PRIMARY KEY IDENTITY(1,1),
    TenLoai NVARCHAR(100) NOT NULL
);
GO

-- 7. Bảng Size Áo (đã bỏ MoTa, TrangThai)
CREATE TABLE SizeAo (
    SizeID INT PRIMARY KEY IDENTITY(1,1),
    TenSize NVARCHAR(20) NOT NULL
);
GO

-- 8. Bảng Màu Sắc (đã bỏ HexCode, TrangThai)
CREATE TABLE MauSac (
    MauSacID INT PRIMARY KEY IDENTITY(1,1),
    TenMau NVARCHAR(50) NOT NULL
);
GO

-- 9. Bảng Khuyến Mãi
CREATE TABLE KhuyenMai (
    KhuyenMaiID INT PRIMARY KEY IDENTITY(1,1),
    TenKM NVARCHAR(200) NOT NULL,
    MoTa NVARCHAR(MAX),
    NgayBatDau DATETIME NOT NULL,
    NgayKetThuc DATETIME NOT NULL,
    LoaiGiamGia INT NOT NULL, -- 1: Giảm %, 2: Giảm tiền trực tiếp
    GiaTriGiam DECIMAL(18,2) NOT NULL,
    TrangThai BIT DEFAULT 1,
    CONSTRAINT CHK_NgayKhuyenMai CHECK (NgayKetThuc > NgayBatDau)
);
GO


-- 10. Bảng Sản Phẩm (Áo)
CREATE TABLE Ao (
    AoID INT PRIMARY KEY IDENTITY(1,1),
    TenAo NVARCHAR(200) NOT NULL,
    LoaiAoID INT NOT NULL,
    ThuongHieuID INT,
    ChatLieuID INT,
    MoTaChiTiet NVARCHAR(MAX),
    TrangThai BIT DEFAULT 1,
    NgayTao DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (LoaiAoID) REFERENCES LoaiAo(LoaiAoID),
    FOREIGN KEY (ThuongHieuID) REFERENCES ThuongHieu(ThuongHieuID),
    FOREIGN KEY (ChatLieuID) REFERENCES ChatLieu(ChatLieuID)
);
GO

-- 11. Bảng Sản Phẩm Chi Tiết (đã bỏ AnhChinh, thêm GiaGoc)
CREATE TABLE AoChiTiet (
    AoChiTietID INT PRIMARY KEY IDENTITY(1,1),
    AoID INT NOT NULL,
    SizeID INT NOT NULL,
    MauSacID INT NOT NULL,
    SoLuongTon INT DEFAULT 0 CHECK (SoLuongTon >= 0),
    GiaGoc DECIMAL(18,2) NOT NULL DEFAULT 0, -- Thêm GiaGoc
    GiaBan DECIMAL(18,2) NOT NULL CHECK (GiaBan > 0),
    TrangThai BIT DEFAULT 1,
    FOREIGN KEY (AoID) REFERENCES Ao(AoID),
    FOREIGN KEY (SizeID) REFERENCES SizeAo(SizeID),
    FOREIGN KEY (MauSacID) REFERENCES MauSac(MauSacID)
);
GO

-- 12. Bảng Khách Hàng
CREATE TABLE KhachHang (
    KhachHangID INT PRIMARY KEY IDENTITY(1,1),
    TenKH NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15) NOT NULL,
    Email VARCHAR(100),
    DiaChi NVARCHAR(255),
   
);
GO

-- 13. Bảng Hóa Đơn
CREATE TABLE HoaDon (
    HoaDonID INT PRIMARY KEY IDENTITY(1,1),
    KhachHangID INT,
    NhanVienID INT NOT NULL,
    KhuyenMaiID INT,
    NgayTao DATETIME DEFAULT GETDATE(),
    TongTien DECIMAL(18,2) NOT NULL,
    TienGiamGia DECIMAL(18,2) DEFAULT 0,
    ThanhTien DECIMAL(18,2) NOT NULL,
    TrangThai INT NOT NULL DEFAULT 1, -- 1: Chờ xử lý, 2: Đã thanh toán, 3: Đã hủy
    GhiChu NVARCHAR(MAX),
    FOREIGN KEY (KhachHangID) REFERENCES KhachHang(KhachHangID),
    FOREIGN KEY (NhanVienID) REFERENCES NhanVien(NhanVienID),
    FOREIGN KEY (KhuyenMaiID) REFERENCES KhuyenMai(KhuyenMaiID)
);
GO

-- 14. Bảng Hóa Đơn Chi Tiết
CREATE TABLE HoaDonChiTiet (
    HDCT_ID INT PRIMARY KEY IDENTITY(1,1),
    HoaDonID INT NOT NULL,
    AoChiTietID INT NOT NULL,
    SoLuong INT NOT NULL CHECK (SoLuong > 0),
    DonGia DECIMAL(18,2) NOT NULL CHECK (DonGia > 0),
    ThanhTien DECIMAL(18,2) NOT NULL,
    FOREIGN KEY (HoaDonID) REFERENCES HoaDon(HoaDonID),
    FOREIGN KEY (AoChiTietID) REFERENCES AoChiTiet(AoChiTietID)
);
GO

-- 15. Bảng Lịch Sử Đăng Nhập (đã bỏ MoTa)
CREATE TABLE LichSuDangNhap (
    LogID INT PRIMARY KEY IDENTITY(1,1),
    TaiKhoanID INT NOT NULL,
    ThoiGian DATETIME DEFAULT GETDATE(),
    IPAddress VARCHAR(50),
    TrangThai BIT NOT NULL, -- 1: Thành công, 0: Thất bại
    FOREIGN KEY (TaiKhoanID) REFERENCES TaiKhoan(TaiKhoanID)
);
GO

-- 16. Bảng Đổi Trả
CREATE TABLE DoiTra (
    DoiTraID INT PRIMARY KEY IDENTITY(1,1),
    HoaDonID INT NOT NULL,
    NhanVienID INT NOT NULL,
    LyDo NVARCHAR(MAX),
    NgayDoiTra DATETIME DEFAULT GETDATE(),
    TrangThai INT NOT NULL DEFAULT 1, -- 1: Chờ xử lý, 2: Đã chấp nhận, 3: Từ chối
    FOREIGN KEY (HoaDonID) REFERENCES HoaDon(HoaDonID),
    FOREIGN KEY (NhanVienID) REFERENCES NhanVien(NhanVienID)
);
GO

-- =============================================
-- THÊM DỮ LIỆU MẪU
-- =============================================

-- Thêm vai trò (2 vai trò)
INSERT INTO VaiTro (TenVaiTro) VALUES 
('Quản lý'),
('Nhân viên bán hàng');

GO

-- Thêm nhân viên (4 người)
INSERT INTO NhanVien (TenNV, SoDienThoai, Email, DiaChi) VALUES
('Nguyễn Văn A', '0987654321', 'nva@example.com', 'Hà Nội'),
('Trần Thị B', '0912345678', 'ttb@example.com', 'Hồ Chí Minh'),
('Lê Văn C', '0978123456', 'lvc@example.com', 'Đà Nẵng'),
('Phạm Thị D', '0965432187', 'ptd@example.com', 'Hải Phòng');
GO

-- Thêm tài khoản (4 tài khoản)
INSERT INTO TaiKhoan (TenDangNhap, MatKhau, NhanVienID, VaiTroID) VALUES
('admin', '123456', 1, 1),
('nhanvien1', '123456', 2, 2),
('nhanvien2', '123456', 3, 2),
('nhanvien3', '123456', 4, 2);
GO

-- Thêm thương hiệu (5 thương hiệu)
INSERT INTO ThuongHieu (TenThuongHieu) VALUES
('Nike'),
('Adidas'),
('Puma'),
('Uniqlo'),
('Zara');
GO

-- Thêm chất liệu (5 chất liệu)
INSERT INTO ChatLieu (TenChatLieu) VALUES
('Cotton'),
('Kaki'),
('Len'),
('Jeans'),
('Lụa');
GO

-- Thêm loại áo (5 loại)
INSERT INTO LoaiAo (TenLoai) VALUES
('Áo thun'),
('Áo sơ mi'),
('Áo khoác'),
('Áo len'),
('Áo hoodie');
GO

-- Thêm size (5 size)
INSERT INTO SizeAo (TenSize) VALUES
('S'),
('M'),
('L'),
('XL'),
('XXL');
GO

-- Thêm màu sắc (5 màu)
INSERT INTO MauSac (TenMau) VALUES
('Đỏ'),
('Xanh dương'),
('Đen'),
('Trắng'),
('Xanh lá');
GO



-- Thêm khách hàng (10 khách hàng)
INSERT INTO KhachHang (TenKH, SoDienThoai, Email, DiaChi) VALUES
('Lê Minh Anh', '0911111111', 'lma@example.com', 'Hà Nội'),
('Trần Văn Bình', '0922222222', 'tvb@example.com', 'Hồ Chí Minh'),
('Nguyễn Thị Chi', '0933333333', 'ntc@example.com', 'Đà Nẵng'),
('Phạm Đức Dũng', '0944444444', 'pdd@example.com', 'Hải Phòng'),
('Hoàng Thị Em', '0955555555', 'hte@example.com', 'Cần Thơ'),
('Vũ Văn Phong', '0966666666', 'vvp@example.com', 'Nghệ An'),
('Đặng Thị Quỳnh', '0977777777', 'dtq@example.com', 'Thanh Hóa'),
('Bùi Xuân Sơn', '0988888888', 'bxs@example.com', 'Quảng Ninh'),
('Lý Thị Tuyết', '0999999999', 'ltt@example.com', 'Lào Cai'),
('Mai Văn Uy', '0900000000', 'mvu@example.com', 'Bình Dương');
GO

-- Thêm áo (10 áo)
INSERT INTO Ao (TenAo, LoaiAoID, ThuongHieuID, ChatLieuID, MoTaChiTiet) VALUES
('Áo thun Nike cổ tròn', 1, 1, 1, 'Áo thun thể thao thoáng mát'),
('Áo sơ mi Adidas dài tay', 2, 2, 2, 'Áo sơ mi công sở lịch sự'),
('Áo khoác Puma mùa đông', 3, 3, 3, 'Áo khoác giữ ấm mùa đông'),
('Áo len Uniqlo cao cấp', 4, 4, 3, 'Áo len mềm mại ấm áp'),
('Áo hoodie Zara trẻ trung', 5, 5, 1, 'Áo hoodie thời trang'),
('Áo thun Adidas cổ tim', 1, 2, 1, 'Áo thun cổ tim năng động'),
('Áo sơ mi Nike ngắn tay', 2, 1, 2, 'Áo sơ mi mát mẻ mùa hè'),
('Áo khoác Uniqlo nhẹ', 3, 4, 4, 'Áo khoác nhẹ dễ phối đồ'),
('Áo len Puma cổ lọ', 4, 3, 3, 'Áo len cổ lọ thanh lịch'),
('Áo hoodie Nike in logo', 5, 1, 1, 'Áo hoodie in logo thương hiệu');
GO

-- Thêm chi tiết áo (20 chi tiết)
INSERT INTO AoChiTiet (AoID, SizeID, MauSacID, SoLuongTon, GiaGoc, GiaBan) VALUES
-- Áo 1
(1, 1, 1, 10, 150000, 250000),
(1, 2, 1, 15, 150000, 250000),
(1, 3, 3, 8, 150000, 250000),
-- Áo 2
(2, 2, 4, 12, 200000, 350000),
(2, 3, 2, 5, 200000, 350000),
-- Áo 3
(3, 3, 3, 7, 300000, 500000),
(3, 4, 3, 3, 300000, 500000),
-- Áo 4
(4, 2, 5, 9, 250000, 400000),
(4, 3, 1, 6, 250000, 400000),
-- Áo 5
(5, 1, 3, 10, 180000, 300000),
(5, 2, 3, 15, 180000, 300000),
-- Áo 6
(6, 3, 2, 8, 170000, 280000),
(6, 4, 4, 5, 170000, 280000),
-- Áo 7
(7, 2, 4, 12, 190000, 320000),
(7, 3, 1, 7, 190000, 320000),
-- Áo 8
(8, 1, 2, 10, 280000, 450000),
(8, 2, 5, 8, 280000, 450000),
-- Áo 9
(9, 3, 3, 6, 230000, 380000),
(9, 4, 1, 4, 230000, 380000),
-- Áo 10
(10, 2, 3, 15, 210000, 350000),
(10, 3, 3, 10, 210000, 350000);
GO


-- Thêm khuyến mãi (10 khuyến mãi từ 2024-2025) với mô tả chi tiết
INSERT INTO KhuyenMai (TenKM, MoTa, NgayBatDau, NgayKetThuc, LoaiGiamGia, GiaTriGiam, TrangThai) VALUES
('Khuyến mãi đầu năm 2024', 
 'Chào đón năm mới 2024 với ưu đãi giảm giá 10% cho toàn bộ sản phẩm áo thun và áo khoác',
 '2024-01-01', '2024-01-31', 1, 10, 1),

('Black Friday 2024', 
 'Siêu sale Black Friday - Giảm tới 30% cho tất cả các sản phẩm, áp dụng cho đơn hàng từ 2 sản phẩm trở lên',
 '2024-11-25', '2024-11-30', 1, 30, 1),

('Giáng sinh 2024', 
 'Ưu đãi Giáng Sinh - Giảm thẳng 200,000đ cho đơn hàng từ 500,000đ. Áp dụng cho tất cả sản phẩm',
 '2024-12-20', '2024-12-25', 2, 200000, 1),

('Tết Nguyên Đán 2025', 
 'Chào Xuân Ất Tỵ - Giảm 15% toàn bộ sản phẩm, đặc biệt giảm thêm 5% khi thanh toán qua ví điện tử',
 '2025-01-20', '2025-02-05', 1, 15, 1),

('8/3/2025', 
 'Tri ân phái đẹp nhân ngày 8/3 - Giảm 20% cho tất cả sản phẩm nữ, tặng kèm voucher 100,000đ cho hóa đơn từ 800,000đ',
 '2025-03-01', '2025-03-08', 1, 20, 1),

('30/4-1/5 2025', 
 'Kỷ niệm ngày Giải phóng miền Nam - Giảm thẳng 150,000đ cho tất cả đơn hàng, không giới hạn giá trị',
 '2025-04-28', '2025-05-05', 2, 150000, 1),

('Back to school 2025', 
 'Mùa tựu trường - Giảm 10% cho các sản phẩm áo thun, áo sơ mi học sinh/sinh viên',
 '2025-08-20', '2025-09-05', 1, 10, 1),

('Halloween 2025', 
 'Khuyến mãi Halloween - Giảm 12% cho các sản phẩm áo phông in họa tiết đặc biệt, tặng kèm phụ kiện cho hóa đơn từ 500,000đ',
 '2025-10-25', '2025-11-01', 1, 12, 1),

('Cuối năm 2025', 
 'Tổng kết năm - Giảm sốc 25% toàn bộ sản phẩm tồn kho, áp dụng từ 15/12 đến hết năm',
 '2025-12-15', '2025-12-31', 1, 25, 1),

('Sinh nhật cửa hàng', 
 'Kỷ niệm 5 năm thành lập - Giảm thẳng 300,000đ cho hóa đơn từ 1,500,000đ. Tặng thẻ thành viên VIP cho khách hàng thân thiết',
 '2025-06-01', '2025-06-07', 2, 300000, 1);
GO

INSERT INTO HoaDon (KhachHangID, NhanVienID, KhuyenMaiID, TongTien, TienGiamGia, ThanhTien, TrangThai) VALUES
(1, 1, 1, 1500000, 150000, 1350000, 2),
(2, 2, NULL, 750000, 0, 750000, 2),
(3, 1, 3, 1200000, 200000, 1000000, 1),
(4, 3, 2, 900000, 90000, 810000, 3),
(5, 2, NULL, 600000, 0, 600000, 2);

INSERT INTO HoaDonChiTiet (HoaDonID, AoChiTietID, SoLuong, DonGia, ThanhTien) VALUES
(1, 1, 2, 250000, 500000),
(1, 3, 1, 500000, 500000),
(1, 5, 1, 300000, 300000),
(2, 2, 1, 350000, 350000),
(2, 4, 1, 400000, 400000),
(3, 6, 3, 280000, 840000),
(4, 7, 2, 320000, 640000),
(4, 8, 1, 450000, 450000),
(5, 9, 1, 380000, 380000),
(5, 10, 1, 350000, 350000);

INSERT INTO DoiTra (HoaDonID, NhanVienID, LyDo, TrangThai) VALUES
(4, 3, N'Sản phẩm không vừa size', 2),
(1, 1, N'Khách đổi màu sản phẩm', 1),
(2, 2, N'Sản phẩm bị lỗi may', 2);

