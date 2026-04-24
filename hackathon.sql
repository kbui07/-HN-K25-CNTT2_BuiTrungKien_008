create database hotel_management;
use hotel_management;

-- Tạo 4 bảng Guests, RoomTypes, Rooms, Reservations với cấu trúc và kiểu dữ liệu hợp lý. Đảm bảo có các khóa chính (PK) và khóa ngoại (FK) để liên kết các bảng.
create table guests (
	guest_id varchar(5) primary key not null,
    full_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(15) not null unique
);

create table roomTypes (
	type_id varchar(5) primary key not null,
    type_name varchar(100) not null unique
);

create table rooms (
	room_id varchar(5) primary key not null,
    room_name varchar(100) not null unique,
    type_id varchar(5) not null,
    price_per_night decimal(10,2) not null,
    capacity int not null,
    foreign key (type_id) references roomTypes (type_id)
);

create table reservations (
	reservation_id int primary key not null auto_increment,
    guest_id varchar(5) not null,
    room_id varchar(5) not null,
    status varchar(20) not null,
    check_in_date date not null,
    foreign key (guest_id) references guests (guest_id),
    foreign key (room_id) references rooms (room_id)
);

-- Thêm dữ liệu vào 4 bảng đã tạo
insert into guests (guest_id, full_name, email, phone)
values
	('G01', 'Lê Văn Tám', 'tam.lv@gmail.com', '0901111111'),
	('G02', 'Bùi Thị Lan', 'lan.bt@gmail.com', '0902222222'),
    ('G03', 'Đỗ Hữu Trọng', 'trong.dh@gmail.com', '0903333333'),
    ('G04', 'Lý Thanh Hà', 'ha.lt@gmail.com', '0904444444'),
    ('G05', 'Trương Vĩnh Ký', 'ky.tv@gmail.com', '0905555555');

insert into roomTypes (type_id, type_name)
values 
	('T01', 'Standard'),
    ('T02', 'Superior'),
    ('T03', 'Deluxe'),
    ('T04', 'Suite');
    
insert into rooms (room_id, room_name, type_id, price_per_night, capacity)
values
	('R01', 'Phòng 101', 'T01', 500000, 2),
    ('R02', 'Phòng 102', 'T01', 500000, 2),
    ('R03', 'Phòng 103', 'T02', 800000, 2),
    ('R04', 'Phòng 104', 'T03', 1200000, 3),
    ('R05', 'Phòng 105', 'T04', 2500000, 4);
    
insert into reservations (guest_id, room_id, status, check_in_date)
values
	('G01', 'R01', 'Booked', '2025-10-01'),
    ('G02', 'R03', 'Checked-in', '2025-10-02'),
    ('G01', 'R02', 'Checked-in', '2025-10-03'),
    ('G04', 'R05', 'Cancelled', '2025-10-04'),
    ('G05', 'R01', 'Booked', '2025-10-05');
    
-- update
-- 'Phòng 401' vừa được nâng cấp, hãy tăng capacity thêm 2 người và tăng price_per_night lên 5%.
update rooms
set capacity = capacity + 2, price_per_night = price_per_night * 1.05
where room_name = 'Phòng 104';

-- Cập nhật số điện thoại của khách hàng có guest_id = 'G03' thành '0999999999'.
update guests
set phone = '0999999999'
where guest_id = 'G03';

-- delete
-- Xóa tất cả các bản ghi đặt phòng trong bảng Reservations có trạng thái là 'Cancelled' và có ngày check-in trước ngày '2025-10-03'.
delete from reservations 
where status = 'Cancelled' and check_in_date < '2025-10-03';

-- select cơ bản 
-- Liệt kê các phòng gồm room_id, room_name, price_per_night có giá mỗi đêm từ 800,000 đến 2,000,000 và có sức chứa (capacity) > 2.
select room_id, room_name, price_per_night
from rooms
where price_per_night between 800000 and 1200000 and capacity > 2;

-- Lấy thông tin full_name, email của những khách hàng có họ là 'Lê'
select full_name, email
from guests
where full_name like 'Lê%';

-- Hiển thị danh sách các lượt đặt phòng gồm reservation_id, guest_id, check_in_date. Sắp xếp theo check_in_date giảm dần
select reservation_id, guest_id, check_in_date
from reservations
order by check_in_date desc;

-- Lấy ra 3 phòng có giá (price_per_night) đắt nhất trong khách sạn.
select * 
from rooms
order by price_per_night desc
limit 3;

-- Hiển thị danh sách room_name, capacity từ bảng Rooms, bỏ qua 2 phòng đầu tiên và lấy 2 phòng tiếp theo (Phân trang).
select room_name, capacity
from rooms 
limit 2 offset 2;

-- select nâng cao
-- Hiển thị danh sách gồm: reservation_id, full_name (của khách), room_name (của phòng) và check_in_date. Chỉ lấy những đơn đặt có trạng thái 'Booked'.
select rs.reservation_id, g.full_name, r.room_name, rs.check_in_date
from reservations rs
join guests g on g.guest_id = rs.guest_id
join rooms r on r.room_id = rs.room_id
where rs.status = 'Booked';

-- Liệt kê tất cả các Loại phòng (RoomType) và tên phòng (room_name) thuộc loại đó. Hiển thị cả những loại phòng chưa có phòng nào.
select rt.type_name, r.room_name
from rooms r
left join roomTypes rt on rt.type_id = r.type_id;

-- Tính tổng số lượt đặt phòng theo từng trạng thái (status). Kết quả gồm hai cột: status và Total_Reservations.
select status, count(*) total_reservations
from reservations 
group by status;

-- Thống kê số lượng phòng mà mỗi khách hàng đã đặt. Chỉ hiển thị tên khách hàng (full_name) có từ 2 lượt đặt trở lên.
select g.full_name
from guests g
join reservations rs on rs.guest_id = g.guest_id
group by g.guest_id
having count(g.guest_id) > 2;

-- Lấy thông tin chi tiết các phòng (room_id, room_name, price_per_night) có giá mỗi đêm nhỏ hơn giá trung bình của tất cả các phòng trong khách sạn.
select room_id, room_name, price_per_night
from rooms
where price_per_night < (
					select avg(price_per_night)
                    from rooms
);

-- Hiển thị full_name và phone của những khách hàng đã từng đặt 'Phòng 101'.
select full_name, phone
from guests 
where guest_id in (
	select guest_id
    from reservations
    where room_id = (
		select room_id
        from rooms
        where room_name = 'Phòng 101'
    )
);
