create database bike_p
use bike_p

Create table categories (
    category_id int primary key,
    category_name varchar(100)
);

BULK INSERT categories 
FROM 'C:\Users\ThinkPad X1\Documents\data1\categories.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2
)

create table brands (
    brand_id int primary key,
    brand_name varchar(100)
);

bulk insert brands 
from 'c:\users\thinkpad x1\documents\data1\brands.csv'
with (
    fieldterminator = ',',
    rowterminator = '\n',
    firstrow = 2
)

create table products (
    product_id int primary key,
    product_name varchar(200),
    brand_id int foreign key references brands(brand_id),
    category_id int foreign key references categories(category_id),
    model_year smallint,
    list_price decimal(10,2)
);

BULK INSERT products 
FROM 'C:\Users\ThinkPad X1\Documents\data1\products.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2
)

CREATE TABLE stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(100),
    street VARCHAR(255),
    city VARCHAR(50),
    state VARCHAR(50),
    zip_code VARCHAR(10)
);

BULK INSERT stores 
FROM 'C:\Users\ThinkPad X1\Documents\data1\stores.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2
)


CREATE TABLE staffs (
    staff_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    phone VARCHAR(20),
    active TINYINT,
    store_id INT FOREIGN KEY REFERENCES stores(store_id),
    manager_id VARCHAR(10)  --null bolganligi uchun qoydim
);

BULK INSERT staffs 
FROM 'C:\Users\ThinkPad X1\Documents\data1\staffs.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2
)

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    phone VARCHAR(20),
    email VARCHAR(100),
    street VARCHAR(255),
    city VARCHAR(50),
    state VARCHAR(50),
    zip_code VARCHAR(10) --bazan zipcode 0dan boshlanishi mumkunligi uchun varchar berdm intda 0 ni olmaydi
);
BULK INSERT customers 
FROM 'C:\Users\ThinkPad X1\Documents\data1\customers.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2
)

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT FOREIGN KEY REFERENCES customers(customer_id),
    order_status TINYINT,
    order_date DATE,
    required_date DATE,
    shipped_date VARCHAR(20),
    store_id INT FOREIGN KEY REFERENCES stores(store_id),
    staff_id INT FOREIGN KEY REFERENCES staffs(staff_id)
);

BULK INSERT orders 
FROM 'C:\Users\ThinkPad X1\Documents\data1\orders.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2
)
CREATE TABLE order_items (
    order_id INT FOREIGN KEY REFERENCES orders(order_id),
    item_id INT,
    product_id INT FOREIGN KEY REFERENCES products(product_id),
    quantity INT,
    list_price DECIMAL(10,2),
    discount DECIMAL(4,2),
    PRIMARY KEY (order_id, item_id)
);

BULK INSERT order_items 
FROM 'C:\Users\ThinkPad X1\Documents\data1\order_items.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2
)


CREATE TABLE stocks (
    store_id INT FOREIGN KEY REFERENCES stores(store_id),
    product_id INT FOREIGN KEY REFERENCES products(product_id),
    quantity INT,
    PRIMARY KEY (store_id, product_id)
);
BULK INSERT stocks 
FROM 'C:\Users\ThinkPad X1\Documents\data1\stocks.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2
)



-- 3.1
create view vw_StoreSalesSummary as
select s.store_name,
sum(i.list_price*i.quantity)  revenue,
count(o.order_id) total_orders,
sum(i.list_price*i.quantity)/count(o.order_id) AOV --ortacha qiymati
from stores s
join orders o
on s.store_id=o.store_id
join order_items i
on o.order_id=i.order_id
group by s.store_name

select * from vw_StoreSalesSummary

-- 3.2

create view vw_topsellingproducts as
select p.product_name,
sum(o.list_price *quantity) total_revenue,
row_number() over(order by sum(o.list_price*o.quantity)  desc) rank
from products p
join order_items o
on p.product_id=o.product_id
group by p.product_name

select *from vw_topsellingproducts

--3.3

create view vw_InventoryStatus as  
select p.product_name,p.product_id,s.quantity,s.store_id
from products p
join stocks s
on p.product_id=s.product_id
where s.quantity<5

select * from vw_InventoryStatus

--3.4


create view vw_StaffPerformance as
select s.staff_id,
sum(i.list_price*i.quantity) revenue ,
count(o.order_id) orders
from staffs s
join orders o
on s.store_id=o.store_id
join order_items i
on o.order_id=i.order_id
group by s.staff_id

select * from vw_StaffPerformance

--3.

create view 	vw_RegionalTrends as
select c.city,
sum(i.list_price*i.quantity) revenue
from customers c
join orders o
on c.customer_id=o.customer_id
join order_items i
on o.order_id=i.order_id
group by c.city

select * from 	vw_RegionalTrends

--3.6
select * from products
select *from categories
select * from order_items


create view vw_SalesByCategory as
select c.category_name,
sum(i.quantity) as volume,
sum(i.list_price * i.quantity) revenue,
sum(i.list_price*i.quantity *(1 -i.discount))margin
from categories c
join products p on c.category_id = p.category_id
join order_items i on p.product_id = i.product_id
group by c.category_name

select * from vw_SalesByCategory

--stored Procedure
-- 1
create procedure sp_calculatestorekpi
    @store_id int
as
begin
 select s.store_name,
   count(distinct o.order_id) as total_orders,
   sum(i.list_price * i.quantity )  total_revenue,
   sum(i.list_price * i.quantity) / count(distinct o.order_id) as aov,
   count(distinct o.customer_id) as total_customers,
   sum(i.quantity) as total_items_sold
 from stores s
 join orders o 
 on s.store_id=o.store_id
  join order_items i
  on o.order_id=i.order_id
  where o.store_id = @store_id
  group by s.store_name
  end
	
	EXEC sp_CalculateStoreKPI @store_id = 1

-- 2
create procedure sp_GenerateRestockList
  @store_id int 
  as 
  begin 
    select p.product_name,p.product_id,s.quantity,s.store_id
from products p
join stocks s
on p.product_id=s.product_id
where s.store_id=@store_id and s.quantity<5
end 

exec sp_GenerateRestockList @store_id=1

-- 3
select * from order_items
select * from orders

Create procedure sp_CompareSalesYearOverYear
    @year1 int,
    @year2 int
as
begin
   select year(o.order_date) as year,
        count(distinct o.order_id) as total_orders,
        sum(oi.list_price * oi.quantity) as total_revenue
   from orders o
   join order_items oi on o.order_id = oi.order_id
   where year(o.order_date) = @year1 
   or year(o.order_date) = @year2
   group by year(o.order_date)
   order by year(o.order_date)
end

exec sp_CompareSalesYearOverYear @year1=2016, @year2=2017
-- 4
select * from customers
select * from orders
select * from order_items
select * from products



CREATE PROCEDURE sp_CustomerSummary
    @customer_id INT
AS
BEGIN
select c.first_name +' '+ c.last_name as full_name,
SUM(i.list_price * i.quantity) as total_spend,
count(o.order_id) orders
from customers c
join orders o
on c.customer_id=o.customer_id
join order_items i
on o.order_id=i.order_id
join products p
on i.product_id=p.product_id
where c.customer_id=@customer_id
group by c.first_name,c.last_name

select top 1   --bitta queryda 2ta group by ishlatib bolmaslsik uchun alohida query qlib ishlatdim
 p.product_name,
 sum(i.quantity) as total_quantity
 from orders o
 join order_items i 
 on o.order_id=i.order_id
 join products p 
 on i.product_id=p.product_id 
 where o.customer_id = @customer_id
 group by p.product_name
 order by sum(i.quantity) desc
end    

  exec sp_CustomerSummary @customer_id=1