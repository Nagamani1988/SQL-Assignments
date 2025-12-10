select * from customers 

delete from customers where custid=101;

---1. Create a procedure which accepts input parameter and inserts the data in the customer table
create procedure Insertcustomers(@custid int ,@custname varchar(200))
AS
BEGIN
insert into customers(custid,custname)
values(@custid,@custname)
END;

EXEC  Insertcustomers
@custid=103,
@custname='Basha'

select * from customers;

drop procedure Insertcustomers



---2.  Create a procedure for orders table , which displays all the purchase 
--made between  1-12-2005  and 2-12-2007 
--(Accept date as parameter_)
select * from orders

create procedure orderstable(@start date, @end date)
as
select * from Orders where orderdate between @start and @end 
exec orderstable '2005-12-1', '2007-12-2'
 
 --3. create a procedure which reads custid as parameter  
--and return qty and produtid 
select * from orders
CREATE procedure getORDERS(@custid int, @quantity int output, @productid int output)
as
begin
select 
 quantity,
  productid
from orders where custid = @custid;
end;
declare @q int, 
@pid int;
exec getORDERS
@custid=1005,
@quantity=@q,
@productId=@pid output 
print @q
print @pid

---4. Write a batch that will check for the existence of the productname 
--“books” if it exists, display the total stock of the book else print  
--“productname books not found”.

select * from Products
UPDATE Products SET ProductName='books' where ProductName='books1'
alter table Products add Stock int;
insert into Products(ProductID,ProductName,ProductCost,Productcategory,stock)
            values(106,'books',100,'Stationary',10)

IF EXISTS (SELECT 1 FROM Products WHERE ProductName = 'books')
BEGIN
    -- If you have a Stock column, use SUM(Stock)
    SELECT SUM(Stock) AS TotalStock
    FROM Products
    WHERE ProductName = 'books';
END
ELSE
BEGIN
    PRINT 'productname books not found';
END



---5.insert  data to customer table via return value of sp_getdata() procedure
select * from customers;


CREATE PROCEDURE sp_getdata
AS
BEGIN
    -- Example: returning fixed values (you can modify logic)
    SELECT 108 AS custid,'Ramyaha' AS custname, 24 AS age, 'Hyderabad' AS caddress, '9876543210' AS cphone;
END;


INSERT INTO customers exec sp_getdata;


---6. Create a procedure to display all customer details where rownumber 
---between 2 to 5 (accept row number as a parameter)
create procedure spgetcustomersbyRowNo(@FromRow int, @ToRow int)
as
begin;
with CTE as( select custid,custname,age,caddress,cphone,Row_Number() OVER(ORDER BY custid)as rn from customers)
select custid,custname,age,caddress,cphone
From CTE
where rn between @FromRow And @ToRow;
end
exec spgetcustomersbyRowNo 2,5;

----7.Create a stored procedure to insert a new employee 
---Create a table Employees and write a stored procedure: 
---• Procedure name: spAddEmployee 
----• Inputs: Name, Department, Salary 
---• Insert the record into Employees table. 
---• Return newly generated CustomerID using SCOPE_IDENTITY().
select * from Employees

CREATE PROCEDURE spAddEmployee
    @Name VARCHAR(100),
    @Department INT,
    @Salary DECIMAL(10,2),
    @NewEmpID INT OUTPUT
AS
BEGIN
    INSERT INTO Employees (EmpName, DeptId, Salary, JoinDate)
    VALUES (@Name, @Department, @Salary, GETDATE());

    -- Return newly generated EmpId
    SET @NewEmpID = SCOPE_IDENTITY();
END

---8.Create a stored procedure with default parameter 
---Create spGetProductsByCategory 
--• Parameter: CategoryName (default should be ‘Electronics’) 
--• Return all products of that category. 
--• Create Procedure WITH ENCRYPTION

select * from Products;

CREATE PROCEDURE spGetProductsByCategory
    @CategoryName VARCHAR(50) = 'Electronics'  -- Default parameter
WITH ENCRYPTION
AS
BEGIN
    SELECT ProductID, ProductName, ProductCost, Productcategory
    FROM Products
    WHERE Productcategory = @CategoryName;
END;


-- Using default parameter (Electronics)
EXEC spGetProductsByCategory;

-- Passing a different category
EXEC spGetProductsByCategory @CategoryName = 'Furniture';

----9. Stored procedure using TRY…CATCH 
--Create spSafeOrderInsert 
--• Insert a new order 
---• If any error occurs, insert error details into an ErrorLog table
select * from orders;

CREATE TABLE ErrorLog (
    ErrorID INT IDENTITY(1,1) PRIMARY KEY,
       ErrorMessage NVARCHAR(4000),
    ErrorDate DATETIME DEFAULT GETDATE());


CREATE PROCEDURE spSafeOrderInsert
    @custid INT,
    @orderdate DATE,
    @products VARCHAR(50),
    @price DECIMAL(10,2),
    @quantity INT,
    @productId INT
AS
BEGIN
    BEGIN TRY
        INSERT INTO Orders (custid, orderdate, products, price, quantity, productId)
        VALUES (@custid, @orderdate, @products, @price, @quantity, @productId);
    END TRY
    BEGIN CATCH
        INSERT INTO ErrorLog (ErrorMessage)
        VALUES (ERROR_MESSAGE());
    END CATCH
END


EXEC spSafeOrderInsert 
    @custid = 1007, 
    @orderdate = '2025-12-02', 
    @products = 'Tablet', 
    @price = 25000, 
    @quantity = 2, 
    @productId = 103;

select * from ErrorLog;

----10.Stored procedure with multiple operations 
---Create spUpdateSalary 
--• Inputs: EmpID, Percentage 
---• Increase employee salary by given percentage 
--• Return updated salary
select * from Employees;

CREATE PROCEDURE spUpdateSalary
    @EmpID INT,
    @Percentage DECIMAL(5,2),
    @UpdatedSalary DECIMAL(10,2) OUTPUT
AS
BEGIN
    -- Increase salary by given percentage
    UPDATE Employees
    SET Salary = Salary + (Salary * @Percentage / 100)
    WHERE EmpId = @EmpID;


    -- Return updated salary
       SELECT @UpdatedSalary = Salary FROM Employees WHERE EmpId = @EmpID;
END;


DECLARE @NewSalary DECIMAL(10,2);

EXEC spUpdateSalary 
    @EmpID =  4,
       @Percentage = 10, 
    @UpdatedSalary = @NewSalary OUTPUT;



