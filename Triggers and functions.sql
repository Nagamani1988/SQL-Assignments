---1. create a function to find the greatest of three numbers
CREATE FUNCTION
dbo.get_GreatestOfThree
(
  @a INT,
  @b INT,
  @c INT
)
Returns INT
AS
Begin
Declare @max INT;
Set @max = @a;
If @b > @max Set @max = @b;
If @c > @max Set @max = @c;
Return @max;
End


Select dbo.get_GreatestOfThree(10,25,7);

----2. create a function to calculate to discount of 10% on price on all the products
select * from Products;
create function applyDiscount
(
  @price int
)
Returns Decimal(10,2)
as
Begin
   Return @price*0.10;
End;

select ProductCost,dbo.applyDiscount(ProductCost) As discount from Products;

---3. create a function to calculate the discount on price as following 
---if productname = 'books' then 10% 
--if productname = toys then 15% 
---else 
---no discount
Insert into Products (ProductId,ProductName,ProductCost)
            values(107,'Toys',500);
select * from Products;
create function getProductsdiscount
(
  @name varchar(20),
  @price decimal(10,2)
)
Returns decimal(10,2)
As
Begin
   Declare @discount Decimal(10,2);
   Set @discount =
   case
        when lower(@name)='books' then  @price *0.10
        when lower(@name)='toys' then @price *0.15
        else 0
       end;
       Return @discount;
End

Select ProductName,ProductCost,dbo.getProductsDiscount(ProductName,ProductCost) as discount
From Products;

---4. create inline function which accepts number and prints last n years of orders made from now 
--(pass n as a parameter)
select * from orders;
create function getlastnyearsorders
(
   @n int
)
Returns table
As
Return
(
   select * from orders
   where orderdate >= DATEADD(Year, -@n,GETDATE())
);

Select * from dbo.getlastnyearsorders(3);

----TRIGGERS----
--1. Create a trigger for table customer, which does not allow 
---the user to delete the record who stays in Bangalore,Chennai,delhi
select * from customers;
create trigger trg_PreventDeleteCity
On customers
After Delete
As
if exists(select 1 from deleted
where caddress in ('Bangalore','Chennai','Delhi'))
Begin
    print('cannot delete this row because of prevented cities');
    Rollback Transaction
End

delete from customers
where caddress = 'Chennai';

---2. Create a triggers for orders which allows the user to insert only books,cd,mobile
select * from orders;
create trigger trg_insertorders
On orders
for insert
As
if exists (select 1 from inserted where products not in ('books','cd','mobile'))
Begin
    print('inserted row is invalid')
    RollBack Transaction
End
---Trigger-----
insert into orders (products,price,quantity,productId) values('laptop',20000,2,12)
---No Trigger---
insert into orders (products,price,quantity,productId) values('cd',100,1,10)

----3. Create a trigger for customer table whenever an item is 
--delete from this table. The corresponding item should be 
--added in customerhistory table.
select * from customers;
CREATE TRIGGER trg_customer_delete
ON customers
FOR DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO customerhistory (custid, custname, age, caddress, cphone)
    SELECT custid, custname, age, caddress, cphone
    FROM deleted;
END;

DELETE FROM customers
WHERE custid = 102;

select * from customerhistory;

-----4. Create update trigger for stock. Display old values and new values
select * from Stock
CREATE TRIGGER trg_Stock_Update
ON Stock
FOR UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        d.StockId      AS Old_StockId,
        d.MinStockLvl  AS Old_MinStockLvl,
        d.MaxStockLvl  AS Old_MaxStockLvl,
        i.StockId      AS New_StockId,
        i.MinStockLvl  AS New_MinStockLvl,
        i.MaxStockLvl  AS New_MaxStockLvl
    FROM deleted d
    INNER JOIN inserted i
        ON d.StockId = i.StockId;
END;

UPDATE Stock
SET MinStockLvl = 25, MaxStockLvl = 40
WHERE StockId = 'stc-11-abc';

