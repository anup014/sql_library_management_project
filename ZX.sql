#Project LIBRARY MANAGEMENT SYSTEM
create database SQL_LIBRARY;
USE SQL_LIBRARY;
create table books(
isbn	varchar(20) primary key,
book_title	VARCHAR(60),
category	VARCHAR(15),
rental_price	FLOAT,
status	VARCHAR(5),
author	VARCHAR(60),
publisher VARCHAR(60)
);
select* from books;

create table employees(
emp_id	varchar(20) primary key,
emp_name	varchar(20),
position	varchar(20),
salary	float,
branch_id varchar(20)			#fk
);
select * from employees;

create table members(
member_id	varchar(20) primary key,
member_name	varchar(20),
member_address	varchar(50),
reg_date date);
select*from members;

create table branch(
branch_id	varchar(20) primary key,
manager_id	varchar(20),
branch_address varchar(50),
contact_no int);
select*from branch;

create table issued_status(
issued_id	varchar(20) primary key,
issued_member_id	varchar(20), 		#fk
issued_book_name	varchar(60),
issued_date	date,
issued_book_isbn varchar(30),			#fk
issued_emp_id varchar(20)				#fk
);
select*from issued_status;

create table return_status(
return_id	varchar(20) primary key,
issued_id	varchar(20),				#fk
return_book_name	varchar(60),
return_date	 date,
return_book_isbn varchar(30)
);
select*from return_status;

#ADDING FOREIGN KEY
alter table employees
add constraint  fk_branch
foreign key (branch_id)
references branch(branch_id);
use sql_library;
#Task 1. Create a New Book Record -- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"
insert into books(isbn,book_title,category,rental_price,status,author,publisher)
values("978-1-60129-456-2","To kill a Mockingbird","Classic","6.00","yes","Harper Lee","J.B. Lippincott & Co.");

#Task 2: Update an Existing Member's Address
update members
set member_address= "JORHAT_BORBHETA"
where member_id = "C104";

#Task 3: Delete a Record from the Issued Status Table -- Objective: Delete the record with issued_id = 'IS121' from the issued_status table.
delete from issued_status
where issued_id="IS121";

#Task 4: Retrieve All Books Issued by a Specific Employee -- Objective: Select all books issued by the employee with emp_id = 'E101'.
select issued_emp_id,issued_book_name from issued_status where issued_emp_id="E101";

#Task 5: List Members Who Have Issued More Than One Book -- Objective: Use GROUP BY to find members who have issued more than one and also show the book name
select issued_member_id , count(issued_book_name) as book_issued , group_concat(issued_book_name separator ",") as Book_name 
from issued_status   group by issued_member_id having count(issued_book_name)>1 order by book_issued asc ;

#CTAS (Create Table As Select) -Task 6: Create Summary Tables: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt**
#JOIN TABLE
use sql_library;
create table summary3
select  b.isbn,count(issue.issued_id),b.book_title
from books as b
join issued_status as issue
on issue.issued_book_isbn=b.isbn
group by b.isbn,b.book_title;
select * from summary3;
select  b.isbn,count(issue.issued_id),b.book_title
from books as b
join issued_status as issue
on issue.issued_book_isbn=b.isbn
group by b.isbn,b.book_title;

#Task 7: Find Total Rental Income by Category:
select b.category as category1,count(issue.issued_id) as no_books, sum(b.rental_price) as Total_rent
from books as b 
join issued_status as issue
on issue.issued_book_isbn=b.isbn
group by 1;

#Task 8 - List Members Who Registered which books how many times?
select mem.member_name as members_name,ist.issued_book_name,count(ist.issued_id)
from issued_status as ist
join members as mem
on ist.issued_member_id=mem.member_id
group by 1;

#Task 9-List Employees with Their Branch Manager's Name and their branch details:
select emp.emp_id,emp.emp_name,emp.position,emp.salary,b.*,emp1.emp_name as manager
from employees as emp
join branch as b
on emp.branch_id=b.branch_id
join employees as emp1
on emp1.emp_id=b.manager_id;

#Task 11. Create a Table of Books with Rental Price Above a Certain Threshold:
create table book_rent_above_5
select isbn, book_title, rental_price
from books group by isbn having rental_price>5 ;
select*from book_rent_above_5;



#filling up the null values in return_status table on the common basis of issued_id
UPDATE return_status AS ret
JOIN issued_status AS iss 
  ON ret.issued_id = iss.issued_id
SET 
  ret.return_book_name = iss.issued_book_name,
  ret.return_book_isbn = iss.issued_book_isbn
WHERE ret.return_book_name IS NULL;



#Task 15: Branch Performance Report Create a query that generates a performance report for 
#each branch, showing the number of books issued, the number of books returned, and the total revenue generated from book rentals.
select brn.* ,count(distinct(iss.issued_book_isbn )) as No_of_book_issued,count(distinct(ret.return_book_isbn))as No_of_book_returned,b.rental_price as Total_rent
from issued_status as iss
left join return_status as ret
on iss.issued_id=ret.issued_id
left join books as b
on iss.issued_book_isbn=b.isbn
left join employees as emp
on iss.issued_emp_id=emp.emp_id
left join branch as brn
on emp.branch_id=brn.branch_id
group by 1;



























