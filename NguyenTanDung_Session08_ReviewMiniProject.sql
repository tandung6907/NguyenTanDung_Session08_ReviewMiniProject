create database miniproject;
set sql_safe_updates = 0;

use miniproject;

-- PHẦN I
-- 1. Tạo bảng : Viết lệnh SQL tạo 4 bảng trên với đầy đủ các ràng buộc đầy đủ
create table customers(
	customer_id			varchar(10)			primary key,
    full_name			varchar(100)		not null,
    license_no			varchar(20)			not null unique,
    phone				varchar(15)			not null,
    address				varchar(200)		
);

create table staffs(
	staff_id			varchar(10)			primary key,
    full_name			varchar(100)		not null,
    branch				varchar(50)			not null,
    salary_base			decimal(15,2),
    performance_score	decimal(3,2)		default 0,
    
    constraint chk_tx_salary
    check (salary_base >= 0),
    
    constraint chk_tx_score
    check (performance_score >= 0 and performance_score <= 5)
);

create table rentals(
	rental_id			int 				auto_increment primary key,
    customer_id			varchar(10),
    staff_id			varchar(10),
    rental_date			timestamp			not null,
    return_date			timestamp			not null,
    `status`			enum('Cancelled','Booked', 'PickedUp', 'Returned'),
    
    constraint fk_tx_customer
    foreign key (customer_id) references customers(customer_id),
    
    constraint fk_tx_staff
    foreign key (staff_id) references staffs(staff_id)
);

create table payments(
	payment_id			int 				auto_increment primary key,
    rental_id			int,
    payment_method		varchar(50)			not null,
    payment_date		timestamp			default (current_timestamp),
    amount				decimal(15,2),
    
    constraint fk_tx_rental
    foreign key (rental_id) references rentals(rental_id),
    
    constraint chk_tx_amount
    check (amount >= 0)
);

-- 2. Chèn dữ liệu : Thêm ít nhất 5 khách hàng, 5 nhân viên, 5 hợp đồng và 5 phiếu thanh toán (đảm bảo tính logic về thời gian và mã liên kết).
-- Customers
insert into customers 
values
	('C001', 'Nguyen Van A', 'LIC001', '0901234567', 'Ha Noi'),
	('C002', 'Tran Thi B', 'LIC002', '0912345678', 'Hai Phong'),
	('C003', 'Le Van C', 'LIC003', '0923456789', 'Da Nang'),
	('C004', 'Pham Thi D', 'LIC004', '0934567890', 'Ho Chi Minh'),
	('C005', 'Hoang Van E', 'LIC005', '0945678901', 'Can Tho');

-- Staffs
insert into staffs 
values
	('S001', 'Nguyen Van Staff1', 'Branch A', 10000000, 4.5),
	('S002', 'Tran Thi Staff2', 'Branch B', 12000000, 3.8),
	('S003', 'Le Van Staff3', 'Branch A', 9000000, 4.2),
	('S004', 'Pham Thi Staff4', 'Branch C', 11000000, 4.9),
	('S005', 'Hoang Van Staff5', 'Branch B', 9500000, 3.5);

-- Rentals
insert into rentals (customer_id, staff_id, rental_date, return_date, `status`) 
values
	('C001', 'S001', '2026-04-01 08:00:00', '2026-04-05 10:00:00', 'Returned'),
	('C002', 'S002', '2026-04-02 09:00:00', '2026-04-06 11:00:00', 'PickedUp'),
	('C003', 'S003', '2026-04-03 10:00:00', '2026-04-07 12:00:00', 'Booked'),
	('C004', 'S004', '2026-04-04 11:00:00', '2026-04-08 13:00:00', 'Cancelled'),
	('C005', 'S005', '2026-04-05 12:00:00', '2026-04-09 14:00:00', 'Returned');

-- Payments
insert into payments (rental_id, payment_method, amount) 
values
	(1, 'Cash', 500000),
	(2, 'Credit Card', 750000),
	(3, 'Bank Transfer', 600000),
	(4, 'Cash', 0),
	(5, 'E-Wallet', 850000);

-- 3. Cập nhật địa chỉ : Thay đổi địa chỉ của khách hàng C003 thành "Lien Chieu, Da Nang".
update customers
set address = 'Lien Chieu, Da Nang'
where customer_id = 'C003';

-- 4. Tăng lương & Đánh giá: Nhân viên S002 làm việc tốt, hãy tăng salary_base thêm 10% và cập nhật performance_score thành 4.8.
update staffs
set salary_base = salary_base * 1.1, performance_score = 4.8
where staff_id = 'S002';

-- 5. Xóa dữ liệu : Xóa các hợp đồng có trạng thái "Cancelled" và có ngày thuê trước "2024-01-01".
delete from rentals
where `status` = 'Cancelled' and rental_date < '2024-01-01';

-- 6. Ràng buộc (Constraint): Viết lệnh ALTER TABLE để thêm ràng buộc mặc định (DEFAULT) cho cột address trong bảng Customers là "Unknown".
alter table customers
modify address varchar(200) default 'Unknow';

-- 7. Thêm cột (Alter): Thêm cột email (VARCHAR(100)) vào bảng Staffs.
alter table staffs
add email	varchar(100) unique
after full_name;

-- 8. Cập nhật hàng loạt: Giảm 5% giá trị amount trong bảng Payments cho tất cả các giao dịch thực hiện bằng phương thức "Cash".
update payments
set amount = amount * 0.95
where payment_method = 'Cash';

-- 9. Ràng buộc kiểm tra (Check): Thêm một ràng buộc CHECK cho bảng Rentals để đảm bảo return_date phải lớn hơn hoặc bằng rental_date.
alter table rentals
add constraint chk_tx_return_date
check (return_date > rental_date);

-- PHẦN II
-- 1. Liệt kê nhân viên có performance_score từ 4.0 trở lên tại chi nhánh "Hanoi".
-- Tìm khách hàng có tên chứa từ khóa "Hoang" và có cung cấp số điện thoại.
select
	staff_id			as 'Ma Nhan Vien',
    full_name			as 'Ten Nhan Vien',
    performance_score	as 'Diem Danh Gia',
    branch				as 'Chi Nhanh'
from staffs
where branch = 'Branch A' and performance_score > 4;

-- 2. Hiển thị danh sách hợp đồng: rental_id, rental_date, status, sắp xếp theo rental_date mới nhất lên đầu.
select
	rental_id			as 'Ma Hop Dong',
    rental_date 		as 'Ngay Thue',
    `status`			as 'Trang Thai'
from rentals
order by rental_date desc;

-- 3. Lấy 3 bản ghi thanh toán mới nhất có phương thức là 'Credit Card'.
select
	payment_id			as 'Ma Thanh Toan',
    rental_id			as 'Ma Hop Dong',
    payment_method		as 'Phuong Thuc Thanh Toan',
    payment_date		as 'Ngay Thanh Toan',
    amount				as 'Chi Phi'
from payments
where payment_method = 'Credit Card'
limit 3;

-- 4. Hiển thị staff_id, full_name của nhân viên, bỏ qua 3 người đầu tiên và lấy 2 người tiếp theo.
select 
	staff_id 			as 'Ma Nhan Vien',
    full_name			as 'Ten Nhan Vien'
from staffs
limit 2
offset 3;

-- 5. Lọc theo khoảng (Between): Liệt kê các phiếu thanh toán có số tiền (amount) nằm trong khoảng từ 100.000 đến 500.000.
select
	payment_id			as 'Ma Thanh Toan',
    rental_id			as 'Ma Hop Dong',
    payment_method		as 'Phuong Thuc Thanh Toan',
    payment_date		as 'Ngay Thanh Toan',
    amount				as 'Chi Phi'
from payments
where amount between 100000 and 500000;

-- 6. Xử lý thời gian: Hiển thị danh sách các hợp đồng thuê xe (Rentals) được thực hiện trong tháng 10 năm 2024.
select
	rental_id			as 'Ma Hop Dong',
    customer_id			as 'Ma Khach Hang',
    staff_id			as 'Ma Nhan Vien',
    rental_date 		as 'Ngay Thue',
    return_date			as 'Ngay Tra',
    `status`			as 'Trang Thai'
from rentals
where month(rental_date) = 10 and year(rental_date) = 2024;

-- 7. Tìm giá trị duy nhất (Distinct): Lấy danh sách các thành phố (chi nhánh) khác nhau từ bảng Staffs mà không trùng lặp.
select 
	distinct branch		as 'Ten Chi Nhanh'
from staffs;

-- 8. Lọc theo danh sách (In): Tìm các nhân viên làm việc tại chi nhánh "Hanoi" hoặc "Da Nang".
select 
	staff_id			as 'Ma Nhan Vien',
    full_name			as 'Ten Nhan Vien',
    branch				as 'Ten Chi Nhanh'
from staffs
where branch in ('Branch A', 'Branch B');

-- 9. Kiểm tra giá trị trống (Is Null): Liệt kê những khách hàng chưa cập nhật số bằng lái xe (license_no là NULL)
-- Lưu ý: Sinh viên cần chỉnh sửa lại ràng buộc NOT NULL lúc tạo bảng để làm câu này.
select 
	customer_id			as 'Ma Khach Hang',
    full_name			as 'Ten Khach Hang',
    license_no			as 'Bang Lai Xe',
    phone				as 'SDT',
    address				as 'Dia Chi'
from customers
where license_no is null;

-- 11. Hiển thị rental_id, full_name (khách), full_name (nhân viên) và status của các hợp đồng có trạng thái 'PickedUp'.
select 
	r.rental_id 		as 'Ma Hop Dong',
    c.full_name			as 'Ten Khach Hang',
    s.full_name			as 'Ten Nhan Vien',
    r.`status`			as 'Trang Thai'
from rentals r
join staffs s on r.staff_id = s.staff_id
join customers c on r.customer_id = c.customer_id
where `status` = 'PickedUp';

-- 12. Liệt kê tất cả nhân viên và mã hợp đồng họ đã xử lý (bao gồm cả nhân viên chưa có hợp đồng nào).
select 
	r.rental_id			as 'Ma Hop Dong',
    s.staff_id			as 'Ma Nhan Vien',
    s.full_name			as 'Ten Nhan Vien'
from staffs s
left join rentals r on s.staff_id = r.staff_id; 
    
-- 13. Tính tổng doanh thu (SUM(amount)) thu được từ mỗi phương thức thanh toán.
select
	payment_method		as 'Phuong Thuc Thanh Toan',
    sum(amount)			as 'Tong Doanh Thu'
from payments
group by payment_method;

-- 14. Thống kê số lượng hợp đồng mỗi nhân viên đã thực hiện. Chỉ hiện người có trên 2 hợp đồng.
select
    s.staff_id			as 'Ma Nhan Vien',
    s.full_name			as 'Ten Nhan Vien',
    count(r.staff_id)	as 'So Luong Don'
from staffs s
join rentals r on s.staff_id = r.staff_id
group by s.staff_id, s.full_name
having count(r.staff_id) > 2; 

-- 15. Tìm nhân viên có lương cơ bản cao hơn mức lương trung bình của toàn công ty.
select
	staff_id 			as 'Ma Nhan Vien',
    full_name			as 'Ten Nhan Vien',
    branch				as 'Chi Nhanh',
    salary_base			as 'Luong Co Ban',
    (select
		avg(salary_base)
	from staffs)		as 'Luong Trung Binh Toan Cong Ty'
from staffs
where salary_base > (select avg(salary_base) from staffs);

-- 16. Hiển thị tên khách hàng và tổng tiền họ đã chi trả cho các hợp đồng đã hoàn tất ('Returned').
select
	r.rental_id 		as 'Ma San Pham',
	c.full_name			as 'Ten Khach Hang',
    sum(p.amount)		as 'Tong Tien'
from customers c
join rentals r on c.customer_id = r.customer_id
join payments p on p.rental_id = r.rental_id
where r.`status` = 'Returned'
group by c.full_name, r.rental_id;

-- 17. Xuất báo cáo gồm: rental_id, customer_name, staff_name, payment_method và amount.
select
    r.rental_id         as 'ma hop dong',
    c.full_name         as 'ten khach hang',
    s.full_name         as 'ten nhan vien',
    p.payment_method    as 'phuong thuc thanh toan',
    p.amount            as 'so tien'
from rentals r
join customers c on r.customer_id = c.customer_id
join staffs s on r.staff_id = s.staff_id
join payments p on p.rental_id = r.rental_id;
