select * from customers;
 create view v1
 with encryption
 as
 select custid, caddress from customers

 select * from v1

 create view v2
 as
 select custid, caddress from customers
 where custid = 1003
 with check option

 select * from v2

 create view v3
 with schemabinding
 as
 select custid, caddress from dbo.customers

 select * from v3

 -----CTE-----
 ----With aggregate---
 with getmax (a,b) as (
 select sum(age), caddress from Customers group by Caddress
 )
 select * from getmax;

 -----without aggregate---
 with getmax as (
 select age, caddress from customers
 )
 select * from getmax;
 
 ----with aggregate and alias
 with getmax as (
 select sum(age) as total, caddress from customers group by caddress
 )
 select * from getmax