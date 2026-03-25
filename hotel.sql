-- 1-р хэсэг: Өгөгдлийн сан үүсгэх

create database hotel_db;
use hotel_db;
create table guests(
guest_id int not null auto_increment,
first_name varchar(100)not null,
last_name varchar(100) not null,
email varchar(150) not null unique,
phone varchar(20) not null unique,
created_at datetime not null default current_timestamp,
primary key(guest_id)
);

create table rooms(
room_id int not null auto_increment,
room_number varchar(10) not null unique,
room_type enum('single', 'double') not null,
price decimal (10, 2) not null,
is_available tinyint(1) not null default 1,
primary key(room_id)
);

create table bookings(
booking_id int not null auto_increment,
guest_id int not null ,
room_id int not null,
check_in date not null,
check_out date not null,
booked_at datetime not null default current_timestamp,
primary key(booking_id),
constraint fk_booking_guest foreign key(guest_id)
references rooms(room_id) on delete cascade on update cascade
);

CREATE TABLE payments (
payment_id INT NOT NULL AUTO_INCREMENT,
booking_id INT NOT NULL,
amount DECIMAL(10,2) NOT NULL,
method ENUM('cash','card','transfer') NOT NULL,
paid_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
PRIMARY KEY (payment_id),
CONSTRAINT fk_payment_booking FOREIGN KEY (booking_id)
REFERENCES bookings(booking_id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- 2-р хэсэг: INSERT өгөгдөл оруулах

INSERT INTO guests (first_name, last_name, email, phone) VALUES
('Bat', 'Bold', 'bat.bold@mail.mn', '99001122'),
('Oyun', 'Erdene', 'oyun.e@mail.mn', '99003344'),
('Dolgion', 'Gantulga','dolgion.g@mail.mn', '99005566'),
('Enkh', 'Tulga', 'enkh.t@mail.mn', '99007788'),
('Narantsetseg','Damba','naran.d@mail.mn', '99009900');

INSERT INTO rooms (room_number, room_type, price) VALUES
('101', 'single', 80000.00),
('102', 'single', 80000.00),
('201', 'double', 140000.00),
('202', 'double', 140000.00),
('301', 'suite', 250000.00);

INSERT INTO bookings (guest_id, room_id, check_in, check_out) VALUES
(1, 1, '2025-01-10', '2025-01-13'),
(2, 3, '2025-01-12', '2025-01-15'),
(3, 5, '2025-01-14', '2025-01-18'),
(1, 2, '2025-02-01', '2025-02-04'),
(4, 3, '2025-02-10', '2025-02-12'),
(2, 4, '2025-02-15', '2025-02-17'),
(5, 1, '2025-03-01', '2025-03-03');

INSERT INTO payments (booking_id, amount, method) VALUES
(1, 240000.00, 'card'),
(2, 420000.00, 'cash'),
(3, 1000000.00,'transfer'),
(4, 240000.00, 'card'),
(5, 280000.00, 'cash'),
(6, 280000.00, 'card'),
(7, 160000.00, 'transfer');

-- 3-р хэсэг: SQL Query – JOIN & Aggregation

-- 1. Зочин, өрөө, захиалгын огноог хамтад нь харуулах (JOIN)
SELECT
g.guest_id,
CONCAT(g.first_name, ' ', g.last_name) AS guest_name,
r.room_number,
r.room_type,
b.check_in,
b.check_out
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
JOIN rooms r ON b.room_id = r.room_id
ORDER BY b.check_in;

-- 2. Өрөө бүр хэдэн удаа захиалагдсан (COUNT, GROUP BY)
SELECT
r.room_number,
r.room_type,
COUNT(b.booking_id) AS total_bookings
FROM rooms r
LEFT JOIN bookings b ON r.room_id = b.room_id
GROUP BY r.room_id, r.room_number, r.room_type
ORDER BY total_bookings DESC;

-- 3. Хамгийн их захиалагдсан өрөөг олох
SELECT
r.room_number,
r.room_type,
COUNT(b.booking_id) AS total_bookings
FROM rooms r
JOIN bookings b ON r.room_id = b.room_id
GROUP BY r.room_id, r.room_number, r.room_type
ORDER BY total_bookings DESC
LIMIT 1;

-- 4. 2 ба түүнээс дээш удаа захиалга хийсэн зочид (HAVING)
SELECT
g.guest_id,
CONCAT(g.first_name, ' ', g.last_name) AS guest_name,
COUNT(b.booking_id) AS booking_count
FROM guests g
JOIN bookings b ON g.guest_id = b.guest_id
GROUP BY g.guest_id, guest_name
HAVING COUNT(b.booking_id) >= 2
ORDER BY booking_count DESC;


-- 4-р хэсэг: Онол 


/*
Асуулт 1:
NOT NULL болон UNIQUE constraint-ийн ялгаа юу вэ?
Ямар тохиолдолд тус бүрийг ашиглах вэ?

NOT NULL:
 Тухайн багана заавал утгатай байхыг шаарддаг.
 NULL (хоосон) утга оруулахыг хориглоно.
 Жишээ: guest-ийн first_name, last_name заавал байх ёстой тул NOT NULL.

UNIQUE:
 Тухайн баганын утга бүх мөрөнд давтагдахгүй байхыг баталгаажуулдаг.
 NULL утгыг зөвшөөрдөг (MySQL-д олон NULL байж болно).
 Жишээ: guests.email, guests.phone — хоёр зочин ижил имэйл/утасгүй байх ёстой.

Хослуулан ашиглах:
 email VARCHAR(150) NOT NULL UNIQUE 
заавал байх ёстой БА давтагдахгүй байх ёстой.

Асуулт 2:
INNER JOIN ба LEFT JOIN-ийн ялгаа юу вэ? Hotel систем дээр жишээгээр тайлбарла.
INNER JOIN:
2 хүснэгтэнд 2лаа тохирох мөрийг л буцаана.
Жишээ: booking INNER JOIN guests
захиалгатай зочдыг л харуулна. Захиалга хийгээгүй зочдыг харуулахгүй.

LEFT JOIN:
Зүүн талын хүснэгтийг бүгдийг нь буцаана, баруун тал тохирохгүй бол NULL.
Жишээ: guest LEFT JOIN  bookings
захиалга хийгээгүй зочдын нэр ч гарна, booking талд NULL байна.

HOTEL систем дээр:
Бүх зочдын жагсаалт(захиалга хийсэн эсэх хамаагүй)- LEFT JOIN
Зөвхөн захиалга хийсэн зочдыг харах бол INNER JOIN

Асуулт 3:
1 хэрэглэгчид бүх эрх (ALL PRIVILEGES) өгөх нь ямар эрсдэлтэй вэ?

1. Аюулгүй байдлын эрсдэл:
- Хэрэглэгч бүх хүснэгтийг устгах, өөрчлөх боломжтой болно.
- Өөр хэрэглэгч үүсгэх, эрх өгөх боломжтой болно 
2. Өгөгдөл алдагдах эрсдэл:
- Санамсаргүй DELETE, DROP хийвэл бүх өгөгдөл устана.


*/

-- 5-р хэсэг Хэрэглэгч ба эрх

create user 'admin_user'@'localhost' identified by 'Admin@2026';
grant all privileges on hotel_db.* to 'admin_user'@'localhost' with grant option;

create user 'report_user'@'localhost' identified by 'Report@2026';
grant all privileges on hotel_db.* to 'report_user'@'localhost';
flush privileges;
show grants for 'admin_user'@'localhost';
show grants for 'report_user'@'localhost';

