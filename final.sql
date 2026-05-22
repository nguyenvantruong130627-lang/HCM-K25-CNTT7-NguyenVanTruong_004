create database final_db;
use final_db;

create table Readers(
	reader_id int primary key auto_increment,
    full_name varchar(100) not null, 
    email varchar(255) unique not null,
    phone_number varchar(15) unique not null,
    created_at date default (current_date )
);

create table Membership_Details(
	card_id varchar(10) primary key,
    reader_id int unique not null,
    card_rank varchar(10) not null,
    expiry date not null  ,
    citizen_id varchar(10) not null unique,
    foreign key (reader_id) references Readers(reader_id)
    
);

create table Categories (
	category_id int primary key auto_increment,
    category_name varchar(100) not null unique,
    description text not null
);

create table Books (
	book_id int primary key auto_increment,
    title varchar(100) not null unique,
    author varchar(100) not null,
    category_id int not null,
    price decimal(10,2) not null,
    constraint ck_price check(price > 0),
    stock_quantity int not null,
    constraint ck_stock_quantity check(stock_quantity >= 0),
    foreign key (category_id) references Categories(category_id)
);

create table Loan_Records (
	loan_id int primary key auto_increment,
    reader_id int not null,
    book_id int not null,
    borrow_date date not null,
    due_date date not null,
    constraint ck_due_date check(due_date > borrow_date),
    return_date date,
    foreign key (reader_id) references Readers(reader_id),
    foreign key (book_id) references Books(book_id)
);

insert into Readers (full_name, email, phone_number, created_at )
values 
('Nguyen Van A', 'anv@gmail.com', '901234567' , '2022-01-15'),
('Tran Thi B', 'btt@gmail.com', '912345678' , '2022-05-20'),
('Le Van C', 'cle@yahoo.com', '922334455' , '2023-02-10'),
('Pham Minh D', 'dpham@hotmail.com', '933445566' , '2023-11-05'),
('Hoang Anh E', 'ehoang@gmail.com', '944556677' , '2023-01-12');


insert into Membership_Details (card_id, reader_id, card_rank, expiry, citizen_id )
values 
('CARD-001', 1, 'Standard' , '2025-01-15' , '123456789'),
('CARD-002', 2, 'VIP' , '2025-05-20' , '234567890'),
('CARD-003', 3, 'Standard' , '2024-02-10' , '345678901'),
('CARD-004', 4, 'VIP' , '2025-11-05' , '456789012'),
('CARD-005', 5, 'Standard' , '2026-01-12' , '567890123');



insert into Categories (category_name, description)
values 
('IT', 'Sách về công nghệ thông tin và lập trình'),
('Kinh Te', 'Sách kinh doanh, tài chính, khởi nghiệp'),
('Van Hoc', 'Tiểu thuyết, truyện ngắn, thơ '),
('Ngoai Ngu', 'Sách học tiêng Anh, Nhật, Hàn'),
('Lich Su', 'Sách nghiên cứu lịch sử, văn hóa');



insert into Books (title, author, category_id, price, stock_quantity)
values 
('Clean Code', 'Robert C.Martin', 1, 450000, 10),
('Dac Nhan Tam', 'Dale Carnegie', 2, 150000, 50),
('Harry Potter 1', 'J.K.Rowling', 3, 250000, 5),
('IELTS Reading', 'Cambridge', 4, 180000, 0),
('Dai Viet Su Ky', 'Le Van Huu', 5, 300000, 20);



insert into Loan_Records (loan_id,reader_id, book_id, borrow_date,due_date, return_date )
values
(101, 1, 1, '2023-11-15', '2023-11-22', '2023-11-20'),
(102, 2, 2, '2023-12-01', '2023-12-8', '2023-12-05'),
(103, 1, 3, '2024-01-10', '2024-01-17', null),
(104, 3, 4, '2023-05-20', '2023-05-27', null),
(105, 4, 1, '2023-01-18', '2024-01-25', null);

-- sach it va > 200000


select book_id, title, price from Books 
where category_id in (select category_id from Categories where category_name = 'IT') and price > 200000;


-- lay thong tin doc gia da dang ky 2022 va email like @gamil.com

select reader_id, full_name, email from Readers 
where year(created_at) = 2022 and email LIKE '%@gmail.com';

-- hien thi 5 sach gia cao nhat sap xep giam daan , bo 2 cuon dat nhat 


select * from (select * from Books 
order by price desc
limit 5 offset 2) price_asc
order by price asc;



-- hien thi cac sach chua tra 
select  loan_id, full_name, title, borrow_date, due_date from Loan_Records l
join Readers r on r.reader_id = l.reader_id
join Books b on b.book_id = l.book_id
where loan_id in (select loan_id from Loan_Records where return_date is null);

-- tinh luong sach ton kho cua tung doanh muc , chi hien thi > 10

select category_name, sum(stock_quantity) stock_categories from Books b
join Categories c on c.category_id = b.category_id
group by b.category_id
having stock_categories > 10;

-- vip nhung chx mua sach 

select full_name from Loan_Records l
join readers r on r.reader_id = l.reader_id
join books b on b.book_id = l.book_id
join Membership_Details m on m.reader_id = r.reader_id
where m.card_rank = 'VIP' and l.reader_id not in (select reader_id from Loan_Records);

-- index cặp 
create index idx_loan_date on Loan_Records(borrow_date,return_date);

-- view hienj thi tra dung hen 
create view vw_overdue_loans as 
select  loan_id, full_name, title, borrow_date, due_date from Loan_Records l
join Readers r on r.reader_id = l.reader_id
join Books b on b.book_id = l.book_id
where due_date < return_date;

-- trigger update stock
delimiter //
create trigger trg_after_loan_insert 
after insert on Loan_Records
for each row
begin
	update Books set stock_quantity = stock_quantity - 1 where book_id = new.book_id ;

end //

delimiter ;





-- kiem tra con hang hay khong 
delimiter //
create procedure sp_check_availability(p_book_id int, out p_message text)
begin
	select case 
					when stock_quantity = 0 then  p_message = 'hết hàng '
                    when stock_quantity > 0 and stock_quantity <= 5 then p_message = 'sắp hết'
                    else 
						p_message = 'còn hàng' 
					end as ck_stock
    from books 
    where book_id = p_book_id;

end //

delimiter ;


-- transaction tra sach 
delimiter //
create procedure sp_return_book_transaction (p_loan_id int)
begin
	declare p_due_date date;
    declare p_return_date date;
    select due_date into p_due_date from Loan_Records where loan_id = p_loan_id;
    select return_date into p_return_date from Loan_Records where loan_id = p_loan_id;
	start transaction;
    if p_due_date < p_return_date and p_return_date is not null then 
    rollback;
    signal sqlstate '45000'
    set message_text = 'Sách đã trả rồi';
    end if ;
    update Loan_Records set return_date = now() where loan_id = p_loan_id;
	update Books set stock_quantity = stock_quantity + 1 where book_id = (select book_id from Loan_Records where loan_id = p_loan_id) ;
    commit ;
    
end //

delimiter ;











