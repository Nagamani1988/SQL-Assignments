--1.Basic Cursor – Print All Employee Names 
---Create a cursor on an Employees table to print each employee’s name one by one.
select * from Employees;
Declare @EmpName Varchar(100);
Declare emp_cursor Cursor For
    Select EmpName
    From Employees;
Open emp_cursor;
Fetch Next From emp_cursor Into @EmpName;
While @@Fetch_Status = 0
Begin
    Print 'Employee Name: ' + @EmpName;
    Fetch Next From emp_cursor Into @EmpName;
End
Close emp_cursor;
Deallocate emp_cursor;

---2. Cursor to Update Salary 
--Create a cursor that increases each employee’s salary by 10%. 
--Update the table inside the cursor loop.
Declare @EmpId Int;
Declare @Salary Decimal(10,2);
Declare salary_cursor Cursor For
    Select EmpId, Salary
    From Employees;
    Open salary_cursor;
Fetch Next From salary_cursor Into @EmpId, @Salary;
While @@Fetch_Status = 0
Begin
   Update Employees
    Set Salary = @Salary * 1.10
    Where EmpId = @EmpId;
 Print 'Updated EmpId ' + Cast(@EmpId AS Varchar(10)) +
          ' New Salary: ' + Cast(@Salary * 1.10 AS Varchar(20));
 Fetch Next From salary_cursor Into @EmpId, @Salary;
 End
 Close salary_cursor;
 Deallocate salary_cursor;

---3.Cursor with Conditional Logic 
--Fetch all orders. 
--While looping: 
--• If quantity > 10 → give 5% discount 
--• If quantity <= 10 → give 2% discount 
---Update each order accordingly.
select * from orders;
Declare @orderid INT,
        @quantity INT,
        @price DECIMAL(18,2),
        @discount DECIMAL(18,2);

Declare order_cursor Cursor For
Select orderid, quantity, price
From orders;

Open order_cursor;
Fetch Next From order_cursor Into @orderid, @quantity, @price;
While @@Fetch_Status = 0
Begin
    If @quantity > 10
        Set @discount = @price * 0.05;   
    Else
        Set @discount = @price * 0.02;   

    Update orders
    Set price = @price - @discount
    Where orderid = @orderid;

    Fetch Next FRrom order_cursor Into @orderid, @quantity, @price;
End;
Close order_cursor;
Deallocate order_cursor;

---4.Cursor to Copy Data From One Table to Another 
---Read records from OldProducts table using a cursor and insert them into NewProducts.
select * from Products;
