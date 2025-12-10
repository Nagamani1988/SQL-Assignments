---1. Basic Transaction — Commit / Rollback 
--Create a table BankAccount with sample records. 
---Write a transaction that transfers money from one account to another. 
---If the source account balance becomes negative, roll back the transaction; otherwise commit
CREATE TABLE BankAccount (
    AccountID int primary key,
    AccountName Varchar(50),
    Balance Decimal(10,2)
);


Insert Into BankAccount  (AccountId,AccountName,Balance)
              values      (1, 'Mani', 1000.00),
                          (2, 'Sam', 500.00);

select * from BankAccount ;

Begin Tran;

-- transfer amount
Declare @amount Decimal(10,2) = 300;

-- deduct from Mani (AccountID = 1)
UPDATE BankAccount
Set Balance = Balance - @amount
Where AccountID = 1;

-- check balance
Declare @bal Decimal(10,2);
Select @bal = Balance From BankAccount Where AccountID = 1;

If (@bal < 0)
Begin
    Rollback;
    Print 'Transaction Rolled Back – Balance became negative.';
End
Else
Begin
    UPDATE BankAccount
    Set Balance = Balance + @amount
    Where AccountID = 2;
    
    Commit;
    Print 'Transaction Successful – Money transferred.';
End;

---2. Using SAVEPOINT 
--Insert three new records into a table Orders. 
--Create a SAVEPOINT after each insert. 
--Rollback only the second insert using the SAVEPOINT, then commit the remaining inserts.
select * from orders;

Begin Tran;

-- 1st insert
Insert Into orders (custid, orderid, orderdate, products, price, quantity, productId)
Values (2001, 21, '2025-12-05', 'cd', 1500, 1, 201);
SAVE TRAN Save1;

-- 2nd insert
Insert Into orders (custid, orderid, orderdate, products, price, quantity, productId)
Values (2002, 22, '2025-12-05', 'Mobile', 800, 1, 202);
Save Tran Save2;

-- 3rd insert
Insert Into orders (custid, orderid, orderdate, products, price, quantity, productId)
Values (2003, 23, '2025-12-05', 'cd', 3500, 1, 203);
Save Tran Save3;

Roll Back Tran Save2;

Commit Tran;

---3. Handling Errors with TRY…CATCH 
---Write a transaction that updates prices in a Products table. 
---Introduce a division-by-zero error inside the transaction. 
---Use TRY…CATCH to rollback the transaction and log the error message in a separate Errorlog table

select * from Products;

select * from Errorlog1;

CREATE TABLE ErrorLog1 (
    ErrorID Int Identity(1,1) Primary key,
    ErrorMessage Nvarchar(4000),
    ErrorTime DateTime Default GETDATE()
);

Begin Try
    Begin Tran;

    -- Update product prices
    UPDATE Products
    SET ProductCost = ProductCost + 500;

    
    Declare @x Int = 10, @y Int = 0;
    Declare @z Int = @x / @y;   -- This will cause an error

    Commit Tran;
End Try
Begin Catch
    Roll Back Tran;

   Insert Into ErrorLog1 (ErrorMessage)
   Values (ERROR_MESSAGE());
End Catch;

----4. Nested Transactions 
---Create nested transactions: 
---• Outer transaction inserts a customer 
---• Inner transaction inserts an order for the customer 
---• Force an error in the inner transaction 
---Practice observing whether the outer transaction is committed or rolled back.
select * from customers;
select * from orders;

begin try

    -- outer transaction
    begin tran outertran;
    print 'outer transaction started';

    insert into customers (custname)
    values ('nestedtxcustomer');

    declare @custid int = scope_identity();
    print 'inserted customer id = ' + cast(@custid as varchar);

    -- inner transaction
    begin try
        begin tran innertran;
        print 'inner transaction started';

        -- forced error: quantity = null
        insert into orders (custid, orderdate, products, price, quantity, productid)
        values (
            @custid,
            getdate(),
            'errorproduct',
            20000,
            null,       -- this forces the error
            102         -- valid product from your products table
        );

        commit tran innertran;
        print 'inner transaction committed';
    end try
    begin catch
        print 'inner transaction error: ' + error_message();
        rollback tran innertran;
        print 'inner transaction rolled back';
    end catch;

    commit tran outertran;
    print 'outer transaction committed';

end try
begin catch
    print 'outer catch: ' + error_message();
    rollback tran outertran;
    print 'outer transaction rolled back';
end catch;

-----5.Isolation Level – Dirty Read 
---Use two sessions: 
--• Session 1: Open a transaction, update a row, but don’t commit 
--• Session 2: Use SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED and read the same row 
--Check whether dirty reads are allowed.


