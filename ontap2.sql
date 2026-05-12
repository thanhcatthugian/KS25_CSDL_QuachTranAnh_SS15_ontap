drop database if exists ontap2; -- 2h18
create database ontap2;
use ontap2;

create table units(
unit_id int primary key auto_increment,
unit_name  varchar(50) not null,
location  varchar(50) not null,
commander_name  varchar(50) not null
);

create table soldiers(
soldier_id  int primary key,
full_name  varchar(50) not null,
rank_level  varchar(50),
phone_number varchar(15) not null unique,
unit_id int,
foreign key(unit_id)references units(unit_id),
birth_date date not null 
);

create table missions(
mission_id  int primary key,
mission_name varchar(50) not null,
start_date date,
budget decimal(18,2) check(budget >= 0),
status  enum('Planned','Ongoing','Completed')
);

create table assignments(
assignment_id  int primary key auto_increment,
soldier_id  int,
foreign key(soldier_id)references soldiers(soldier_id),
mission_id int,
foreign key(mission_id) references missions(mission_id),
role varchar(50),
assigned_date  date default(now())
);

create table training_logs(
log_id  int primary key auto_increment,
soldier_id int,
foreign key(soldier_id )references soldiers(soldier_id ),
activity_name  varchar(50) not null,
result_score decimal(4,2) check(result_score between 0.0 and 10.0) default 5.0,
log_date date
);

insert into units(unit_name,location,commander_name)
values
('Sư đoàn Bộ binh 1', 'Hà Nội', 'Nguyễn Chí Thanh'),
('Lữ đoàn Đặc công 2', 'Nha Trang', 'Phạm Văn Trà'),
('Trung đoàn Pháo binh 3', 'Đà Nẵng', 'Trần Can'),
('Sư đoàn Không quân 4', 'Biên Hòa', 'Lê Trọng Tấn'),
('Bộ tư lệnh Vùng 5 Hải quân', 'Phú Quốc', 'Nguyễn Văn Hiến');

insert into soldiers(soldier_id,full_name,rank_level,phone_number,unit_id,birth_date)
values
(101, 'Nguyễn Văn Quyết', 'Thượng úy', '090111222', 1, '1995-05-15'),
(102, 'Trần Minh Chiến', 'Trung úy', '090333444', 1, '1998-11-20'),
(103, 'Lê Hồng Anh', 'Thiếu tá', '091555666', 2, '1985-02-10'),
(104, 'Phạm Đức Thắng', 'Thượng úy', '098777888', 3, '2001-07-25'),
(105, 'Hoàng Phi Hổ', 'Binh nhất', '097999000', 5, '2003-12-30');

insert into missions(mission_id,mission_name,start_date,budget,status)
values
(501, 'Chiến dịch Xanh', '2024-01-01', 600000000, 'Ongoing'),
(502, 'Cứu hộ bão lũ', '2024-05-10', 200000000, 'Completed'),
(503, 'Chiến dịch Biên giới', '2024-06-15', 1500000000, 'Planned'),
(504, 'Diễn tập thực địa', '2024-03-20', 450000000, 'Completed'),
(505, 'Tuần tra biển đảo', '2024-02-15', 800000000, 'Ongoing');

insert into assignments(soldier_id,mission_id,role,assigned_date)
values
(101, 501, 'Chỉ huy mũi nhọn', '2024-01-01'),
(102, 501, 'Trinh sát', '2024-01-01'),
(103, 502, 'Đội trưởng cứu hộ', '2024-05-10'),
(104, 504, 'Pháo thủ', '2024-03-20'),
(105, 505, 'Tuần tra viên', '2024-02-15');

insert into training_logs(soldier_id,activity_name,result_score,log_date)
values
(101, 'Bắn súng AK47', 9.5, '2024-01-10'),
(102, 'Chạy vũ trang 10km', 4.5, '2023-12-15'),
(103, 'Chiến thuật đặc công', 8.0, '2024-02-20'),
(104, 'Kỹ thuật pháo binh', 2.5, '2023-11-05'),
(105, 'Bơi sinh tồn', 7.0, '2024-03-01');

update missions
set budget = budget * 1.15
where status = 'Ongoing' and budget < 500000000;

delete from training_logs where result_score < 3.0 and year(log_date) < 2024;

select full_name, rank_level,unit_id from soldiers
where rank_level = 'Thượng úy' or unit_id = 1;

select * from missions 
where budget between 100000000 and 500000000 and mission_name like 'Chiến dịch%';

select * from soldiers
order by birth_date
limit 3 offset 3;

select s.full_name,u.unit_name,m.mission_name,a.role
from soldiers as s inner join units as u inner join missions as m inner join assignments as a
on u.unit_id = s.unit_id and a.soldier_id = s.soldier_id and m.mission_id = a.mission_id;

select u.unit_name,sum(m.budget) as totalBudget
from soldiers as s inner join units as u inner join missions as m inner join assignments as a
on u.unit_id = s.unit_id and a.soldier_id = s.soldier_id and m.mission_id = a.mission_id
where m.status  = 'Completed'
group by u.unit_name
having totalBudget > 1000000000;


select s.full_name, t.result_score
from training_logs as t inner join soldiers as s
on s.soldier_id = t.soldier_id
where t.result_score > (
select avg(result_score)
from training_logs -- 249
)
order by t.result_score desc
limit 1;

create index idx_compo on soldiers(full_name,rank_level);

create or replace view vw_UnitSummary as
select u.unit_name,count(s.soldier_id),count(distinct a.mission_id) -- 253
from soldiers as s inner join units as u inner join missions as m inner join assignments as a
on u.unit_id = s.unit_id and a.soldier_id = s.soldier_id and m.mission_id = a.mission_id
group by u.unit_name;

select * from vw_UnitSummary;

delimiter //
create trigger trg_upd_stats
after update on missions
for each row
begin
	if new.status = 'Completed' then
    insert into training_logs(activity_name,log_date)
	values
    ('Mission Accomplished',now());
    end if;
    
end
// delimiter ;

update missions 
set status = 'Completed'
where mission_id = '501';
select * from training_logs;

delimiter //
create trigger auto_add_rank
before insert on soldiers
for each row
begin
	if new.rank_level is null then
    set new.rank_level = 'Binh nhì';
    end if;
end
// delimiter ;

insert into soldiers(soldier_id,full_name,phone_number,unit_id,birth_date)
values
(106, 'Nguyễn Văn Quyền', '090113636', 1, '2000-05-15');

select * from soldiers;

-- 305

delimiter //
create procedure checkranking(
	in p_soldierid int,
    out p_ann varchar(100)
)
begin
	declare cur_score decimal(4,2);
    select result_score into cur_score
    from training_logs
    where soldier_id = p_soldierid;
    
    if cur_score > 8.0 then
    set p_ann = 'Excellent';
    elseif cur_score between 5.0 and 8.0 then
    set p_ann = 'Good';
    elseif cur_score < 5.0 then
    set p_ann ='Need Training';
    end if;
end
// delimiter ;

set @ann = '';
call checkranking(102,@ann);
select @ann;

delimiter //
create procedure transfer(
	in p_unitid int,
    in p_soldierid int,
    out p_ann varchar(100)
)
begin
start transaction;
	if not exists(select * from units where p_unitid = unit_id) then
    set p_ann = 'Đơn vị không tồn tại';
    rollback;
    elseif not exists(select*from soldiers where p_soldierid = soldier_id) then
    set p_ann = 'Không có quân nhân này';
    rollback;
    else
    update soldiers
    set unit_id = p_unitid
    where soldier_id = p_soldierid;
    set p_ann = 'Chuyển đổi đơn vị thành công';
    end if;
commit;
end
// delimiter ;
set @ann ='';
call transfer(8,101,@ann);
select @ann;
call transfer(1,109,@ann);
select @ann;
call transfer(1,101,@ann);
select @ann;

select * from soldiers; 