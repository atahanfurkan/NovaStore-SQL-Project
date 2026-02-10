-- veri tabanýný sýfýrlýyorum hata verirse diye
use master
go
if exists (select * from sys.databases where name = 'atahannovastore')
begin
    alter database atahannovastore set single_user with rollback immediate
    drop database atahannovastore
end
go

-- veri tabanýný oluþturuyorum
create database atahannovastore
go
use atahannovastore
go

-- bölüm 1 tablo oluþturma iþlemleri
-- önce kategoriler ve müþteriler
create table categories (
    categoryid int primary key identity(1,1),
    categoryname varchar(50) not null
)

create table customers (
    customerid int primary key identity(1,1),
    fullname varchar(50),
    city varchar(20),
    email varchar(100) unique
)

-- ürünler ve sipariþ tablolarý
create table products (
    productid int primary key identity(1,1),
    productname varchar(100) not null,
    price decimal(10,2),
    stock int default 0,
    categoryid int foreign key references categories(categoryid)
)

create table orders (
    orderid int primary key identity(1,1),
    customerid int foreign key references customers(customerid),
    orderdate datetime default getdate(),
    totalamount decimal(10,2)
)

create table orderdetails (
    detailid int primary key identity(1,1),
    orderid int foreign key references orders(orderid),
    productid int foreign key references products(productid),
    quantity int
)

-- bölüm 2 içeriye veri yükleme
insert into categories values ('elektronik'), ('giyim'), ('kitap'), ('kozmetik'), ('ev')

insert into customers values ('atahan furkan yýldýrým', 'izmir', 'atahan@email.com')
insert into customers values ('ahmet yýlmaz', 'istanbul', 'ahmet@email.com')
insert into customers values ('ayþe demir', 'ankara', 'ayse@email.com')

insert into products values ('gaming laptop', 35000, 15, 1), ('klavye', 1200, 5, 1), ('ybs kitabý', 300, 50, 3)

-- kendime bir sipariþ açýyorum
insert into orders (customerid, totalamount) values (1, 36200)
insert into orderdetails values (1, 1, 1), (1, 2, 1)

-- bölüm 3 raporlama kýsýmlarý
-- stokta az kalanlar
select productname, stock from products where stock < 20 order by stock desc

-- hangi müþteri ne zaman ne almýþ
select c.fullname, c.city, o.orderdate, o.totalamount from customers c inner join orders o on c.customerid = o.customerid

-- atahan furkan isimli müþterinin aldýðý ürünler
select c.fullname, p.productname, p.price from customers c join orders o on c.customerid = o.customerid join orderdetails od on o.orderid = od.orderid join products p on od.productid = p.productid where c.fullname = 'atahan furkan yýldýrým'

-- kategorideki ürün sayýlarý
select c.categoryname, count(p.productid) as urunsayisi from categories c left join products p on c.categoryid = p.categoryid group by c.categoryname

-- müþteri bazlý toplam ciro
select c.fullname, sum(o.totalamount) as toplamciro from customers c join orders o on c.customerid = o.customerid group by c.fullname order by toplamciro desc

-- sipariþten beri kaç gün geçtiði
select orderid, datediff(day, orderdate, getdate()) as kacgunoldu from orders

-- bölüm 4 view oluþturma
go
create view vw_siparisozet as
select c.fullname, o.orderdate, p.productname, od.quantity from customers c join orders o on c.customerid = o.customerid join orderdetails od on o.orderid = od.orderid join products p on od.productid = p.productid;
go