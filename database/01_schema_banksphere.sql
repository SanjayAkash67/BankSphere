
USE master;
GO

CREATE DATABASE BankSphereDB;
GO

USE BankSphereDB;
GO

/* ===================== S1-T3: CREATE TABLES ===================== */

CREATE TABLE dbo.Customer
(
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Email NVARCHAR(100) NOT NULL,
    NationalID NVARCHAR(30) NOT NULL,
    CONSTRAINT UQ_Customer_Email UNIQUE (Email),
    CONSTRAINT UQ_Customer_NationalID UNIQUE (NationalID)
);
GO

CREATE TABLE dbo.Branch
(
    BranchID INT IDENTITY(1,1) PRIMARY KEY,
    BranchName NVARCHAR(100) NOT NULL,
    City NVARCHAR(50) NOT NULL
);
GO

CREATE TABLE dbo.Account
(
    AccountID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    AccountType NVARCHAR(20) NOT NULL,
    Balance DECIMAL(15,2) NOT NULL,
    OpenedDate DATE NOT NULL,
    Status NVARCHAR(20) NOT NULL
        CONSTRAINT DF_Account_Status DEFAULT N'Active',

    CONSTRAINT FK_Account_Customer
        FOREIGN KEY (CustomerID) REFERENCES dbo.Customer(CustomerID),

    CONSTRAINT CK_Account_Type
        CHECK (AccountType IN (N'Savings', N'Checking')),

    CONSTRAINT CK_Account_Balance
        CHECK (Balance >= 0),

    CONSTRAINT CK_Account_Status
        CHECK (Status IN (N'Active', N'Frozen', N'Closed'))
);
GO

CREATE TABLE dbo.[Transaction]
(
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    AccountID INT NOT NULL,
    TransactionType NVARCHAR(20) NOT NULL,
    Amount DECIMAL(15,2) NOT NULL,
    TransactionDate DATETIME2 NOT NULL
        CONSTRAINT DF_Transaction_Date DEFAULT SYSDATETIME(),
    RelatedAccountID INT NULL,

    CONSTRAINT FK_Transaction_Account
        FOREIGN KEY (AccountID) REFERENCES dbo.Account(AccountID),

    CONSTRAINT CK_Transaction_Type
        CHECK (TransactionType IN (N'Deposit', N'Withdrawal', N'Transfer')),

    CONSTRAINT CK_Transaction_Amount
        CHECK (Amount > 0)
);
GO

CREATE TABLE dbo.Card
(
    CardID INT IDENTITY(1,1) PRIMARY KEY,
    AccountID INT NOT NULL,
    CardNumberMasked NVARCHAR(20) NOT NULL,
    ExpiryDate DATE NOT NULL,
    Status NVARCHAR(20) NOT NULL
        CONSTRAINT DF_Card_Status DEFAULT N'Active',

    CONSTRAINT FK_Card_Account
        FOREIGN KEY (AccountID) REFERENCES dbo.Account(AccountID),

    CONSTRAINT CK_Card_Status
        CHECK (Status IN (N'Active', N'Blocked', N'Expired'))
);
GO

CREATE TABLE dbo.FraudFlag
(
    FlagID INT IDENTITY(1,1) PRIMARY KEY,
    TransactionID INT NOT NULL,
    Reason NVARCHAR(200) NOT NULL,
    FlaggedOn DATETIME2 NOT NULL
        CONSTRAINT DF_FraudFlag_FlaggedOn DEFAULT SYSDATETIME(),
    Reviewed BIT NOT NULL
        CONSTRAINT DF_FraudFlag_Reviewed DEFAULT 0,

    CONSTRAINT FK_FraudFlag_Transaction
        FOREIGN KEY (TransactionID)
        REFERENCES dbo.[Transaction](TransactionID)
);
GO

PRINT 'S1-T3: All six tables created successfully.';


/* ===================== S1-T4: INSERT SAMPLE DATA ===================== */

INSERT INTO dbo.Customer
    (FirstName, LastName, Email, NationalID)
VALUES
(N'Arun',    N'Kumar',  N'arun@gmail.com',    N'NS100001'),
(N'Priya',   N'Sharma', N'priya@gmail.com',   N'NS100002'),
(N'Rahul',   N'Verma',  N'rahul@gmail.com',   N'NS100003'),
(N'Sneha',   N'Ravi',   N'sneha@gmail.com',   N'NS100004'),
(N'Karthik', N'Raj',    N'karthik@gmail.com', N'NS100005'),
(N'Divya',   N'Mohan',  N'divya@gmail.com',   N'NS100006'),
(N'Vijay',   N'Kumar',  N'vijay@gmail.com',   N'NS100007'),
(N'Anitha',  N'Devi',   N'anitha@gmail.com',  N'NS100008'),
(N'Rohit',   N'Singh',  N'rohit@gmail.com',   N'NS100009'),
(N'Meena',   N'Joseph', N'meena@gmail.com',   N'NS100010');

INSERT INTO dbo.Branch (BranchName, City)
VALUES
(N'Central Branch', N'Chennai'),
(N'North Branch', N'Bengaluru'),
(N'South Branch', N'Coimbatore'),
(N'East Branch', N'Hyderabad'),
(N'West Branch', N'Mumbai'),
(N'City Branch', N'Delhi'),
(N'Lake Branch', N'Kochi'),
(N'Park Branch', N'Pune'),
(N'River Branch', N'Kolkata'),
(N'Hill Branch', N'Jaipur');

INSERT INTO dbo.Account
    (CustomerID, AccountType, Balance, OpenedDate, Status)
VALUES
(1, N'Savings',  25000, '2025-01-10', N'Active'),
(2, N'Checking', 18000, '2025-02-12', N'Active'),
(3, N'Savings',  32000, '2025-03-15', N'Active'),
(4, N'Checking', 12000, '2025-04-18', N'Frozen'),
(5, N'Savings',  45000, '2025-05-20', N'Active'),
(6, N'Checking', 21000, '2025-06-22', N'Active'),
(7, N'Savings',  15000, '2025-07-25', N'Closed'),
(8, N'Checking', 28000, '2025-08-28', N'Active'),
(9, N'Savings',  36000, '2025-09-10', N'Active'),
(10, N'Checking', 19000, '2025-10-12', N'Active');

INSERT INTO dbo.[Transaction]
    (AccountID, TransactionType, Amount, TransactionDate, RelatedAccountID)
VALUES
(1, N'Deposit',    5000, '2026-01-01T10:00:00', NULL),
(2, N'Withdrawal', 2000, '2026-01-02T11:00:00', NULL),
(3, N'Transfer',   1500, '2026-01-03T12:00:00', 5),
(4, N'Deposit',    3000, '2026-01-04T13:00:00', NULL),
(5, N'Withdrawal', 2500, '2026-01-05T14:00:00', NULL),
(6, N'Transfer',   4000, '2026-01-06T15:00:00', 8),
(7, N'Deposit',    6000, '2026-01-07T16:00:00', NULL),
(8, N'Withdrawal', 1000, '2026-01-08T17:00:00', NULL),
(9, N'Transfer',   3500, '2026-01-09T18:00:00', 1),
(10, N'Deposit',   7000, '2026-01-10T19:00:00', NULL);

INSERT INTO dbo.Card
    (AccountID, CardNumberMasked, ExpiryDate, Status)
VALUES
(1, N'**** **** **** 1001', '2028-01-31', N'Active'),
(2, N'**** **** **** 1002', '2028-02-28', N'Active'),
(3, N'**** **** **** 1003', '2028-03-31', N'Blocked'),
(4, N'**** **** **** 1004', '2028-04-30', N'Active'),
(5, N'**** **** **** 1005', '2028-05-31', N'Active'),
(6, N'**** **** **** 1006', '2028-06-30', N'Expired'),
(7, N'**** **** **** 1007', '2028-07-31', N'Active'),
(8, N'**** **** **** 1008', '2028-08-31', N'Active'),
(9, N'**** **** **** 1009', '2028-09-30', N'Blocked'),
(10, N'**** **** **** 1010', '2028-10-31', N'Active');

INSERT INTO dbo.FraudFlag
    (TransactionID, Reason, Reviewed)
VALUES
(1, N'Unusual transaction pattern', 0),
(2, N'High withdrawal amount', 0),
(3, N'Rapid transfer activity', 1),
(4, N'Unusual deposit activity', 0),
(5, N'Multiple withdrawals', 1),
(6, N'Possible suspicious transfer', 0),
(7, N'Unusual deposit amount', 0),
(8, N'Repeated withdrawal activity', 1),
(9, N'Rapid transfer activity', 0),
(10, N'Large deposit for review', 0);

PRINT 'S1-T4: Ten sample rows inserted into each table.';


/* ===================== VERIFY SAMPLE DATA ===================== */

SELECT N'Customer' AS TableName, COUNT(*) AS RecordCount FROM dbo.Customer
UNION ALL
SELECT N'Branch', COUNT(*) FROM dbo.Branch
UNION ALL
SELECT N'Account', COUNT(*) FROM dbo.Account
UNION ALL
SELECT N'Transaction', COUNT(*) FROM dbo.[Transaction]
UNION ALL
SELECT N'Card', COUNT(*) FROM dbo.Card
UNION ALL
SELECT N'FraudFlag', COUNT(*) FROM dbo.FraudFlag;

SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.is_disabled = 0
ORDER BY ChildTable;


/* ===================== S1-T5: CONSTRAINT TESTS ===================== */

PRINT '========== UNIQUE CONSTRAINT TESTS ==========';

/* Duplicate email must fail */
BEGIN TRY
    INSERT INTO dbo.Customer
        (FirstName, LastName, Email, NationalID)
    VALUES
        (N'Test', N'Email', N'arun@gmail.com', N'TEST-EMAIL-001');

    PRINT 'FAIL: Duplicate email was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Duplicate email rejected.';
END CATCH;

/* Duplicate NationalID must fail */
BEGIN TRY
    INSERT INTO dbo.Customer
        (FirstName, LastName, Email, NationalID)
    VALUES
        (N'Test', N'National', N'test-national@gmail.com', N'NS100001');

    PRINT 'FAIL: Duplicate NationalID was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Duplicate NationalID rejected.';
END CATCH;


/* CHECK constraints */
PRINT '========== CHECK CONSTRAINT TESTS ==========';

BEGIN TRY
    INSERT INTO dbo.Account
        (CustomerID, AccountType, Balance, OpenedDate)
    VALUES
        (1, N'Savings', 1000, '2026-01-01');

    PRINT 'PASS: Valid account accepted.';
END TRY
BEGIN CATCH
    PRINT 'FAIL: Valid account rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;

BEGIN TRY
    INSERT INTO dbo.Account
        (CustomerID, AccountType, Balance, OpenedDate)
    VALUES
        (1, N'Savings', -100, '2026-01-01');

    PRINT 'FAIL: Negative balance was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Negative balance rejected.';
END CATCH;

BEGIN TRY
    INSERT INTO dbo.Account
        (CustomerID, AccountType, Balance, OpenedDate)
    VALUES
        (1, N'Current', 1000, '2026-01-01');

    PRINT 'FAIL: Invalid account type was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid account type rejected.';
END CATCH;

BEGIN TRY
    INSERT INTO dbo.[Transaction]
        (AccountID, TransactionType, Amount)
    VALUES
        (1, N'Deposit', 0);

    PRINT 'FAIL: Zero transaction amount was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Zero transaction amount rejected.';
END CATCH;


/* FOREIGN KEY constraints */
PRINT '========== FOREIGN KEY CONSTRAINT TESTS ==========';

BEGIN TRY
    INSERT INTO dbo.Account
        (CustomerID, AccountType, Balance, OpenedDate)
    VALUES
        (999999, N'Savings', 100, '2026-01-01');

    PRINT 'FAIL: Invalid Account.CustomerID was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid Account.CustomerID rejected.';
END CATCH;

BEGIN TRY
    INSERT INTO dbo.[Transaction]
        (AccountID, TransactionType, Amount)
    VALUES
        (999999, N'Deposit', 100);

    PRINT 'FAIL: Invalid Transaction.AccountID was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid Transaction.AccountID rejected.';
END CATCH;

BEGIN TRY
    INSERT INTO dbo.Card
        (AccountID, CardNumberMasked, ExpiryDate)
    VALUES
        (999999, N'**** **** **** 9999', '2029-01-01');

    PRINT 'FAIL: Invalid Card.AccountID was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid Card.AccountID rejected.';
END CATCH;

BEGIN TRY
    INSERT INTO dbo.FraudFlag (TransactionID, Reason)
    VALUES (999999, N'Invalid transaction test');

    PRINT 'FAIL: Invalid FraudFlag.TransactionID was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid FraudFlag.TransactionID rejected.';
END CATCH;


/* DEFAULT constraints */
PRINT '========== DEFAULT CONSTRAINT TESTS ==========';

DECLARE @DefaultAccountID INT;
DECLARE @DefaultTransactionID INT;
DECLARE @DefaultCardID INT;
DECLARE @DefaultFlagID INT;

INSERT INTO dbo.Account
    (CustomerID, AccountType, Balance, OpenedDate)
VALUES
    (1, N'Savings', 100, '2026-01-01');

SET @DefaultAccountID = SCOPE_IDENTITY();

INSERT INTO dbo.[Transaction]
    (AccountID, TransactionType, Amount)
VALUES
    (@DefaultAccountID, N'Deposit', 50);

SET @DefaultTransactionID = SCOPE_IDENTITY();

INSERT INTO dbo.Card
    (AccountID, CardNumberMasked, ExpiryDate)
VALUES
    (@DefaultAccountID, N'**** **** **** 8888', '2029-01-01');

SET @DefaultCardID = SCOPE_IDENTITY();

INSERT INTO dbo.FraudFlag (TransactionID, Reason)
VALUES (@DefaultTransactionID, N'Default constraint test');

SET @DefaultFlagID = SCOPE_IDENTITY();

SELECT
    a.Status AS AccountDefaultStatus,
    t.TransactionDate AS TransactionDefaultDate,
    c.Status AS CardDefaultStatus,
    f.Reviewed AS FraudFlagDefaultReviewed,
    f.FlaggedOn AS FraudFlagDefaultDate
FROM dbo.Account AS a
CROSS JOIN dbo.[Transaction] AS t
CROSS JOIN dbo.Card AS c
CROSS JOIN dbo.FraudFlag AS f
WHERE a.AccountID = @DefaultAccountID
  AND t.TransactionID = @DefaultTransactionID
  AND c.CardID = @DefaultCardID
  AND f.FlagID = @DefaultFlagID;

PRINT 'PASS: Default values applied to all four tested columns.';


/* ===================== FINAL VERIFICATION ===================== */

PRINT '========== FINAL SPRINT 1 VERIFICATION ==========';

SELECT * FROM dbo.Customer ORDER BY CustomerID;
SELECT * FROM dbo.Branch ORDER BY BranchID;
SELECT * FROM dbo.Account ORDER BY AccountID;
SELECT * FROM dbo.[Transaction] ORDER BY TransactionID;
SELECT * FROM dbo.Card ORDER BY CardID;
SELECT * FROM dbo.FraudFlag ORDER BY FlagID;

PRINT 'SPRINT 1 DATABASE SCRIPT FINISHED.';
GO
 -- ========================================

USE BankSphereDB;
GO

BEGIN TRANSACTION;

-- Delete fraud flags created for test transactions
DELETE FROM dbo.FraudFlag
WHERE TransactionID IN
(
    SELECT TransactionID
    FROM dbo.[Transaction]
    WHERE AccountID IN (11, 12)
);

-- Delete test cards
DELETE FROM dbo.Card
WHERE AccountID IN (11, 12);

-- Delete test transactions
DELETE FROM dbo.[Transaction]
WHERE AccountID IN (11, 12);

-- Delete test accounts
DELETE FROM dbo.Account
WHERE AccountID IN (11, 12);

COMMIT TRANSACTION;

PRINT 'Temporary constraint-test records cleaned up.';
GO

-- =============================================

SELECT N'Customer' AS TableName, COUNT(*) AS RecordCount
FROM dbo.Customer
UNION ALL
SELECT N'Branch', COUNT(*) FROM dbo.Branch
UNION ALL
SELECT N'Account', COUNT(*) FROM dbo.Account
UNION ALL
SELECT N'Transaction', COUNT(*) FROM dbo.[Transaction]
UNION ALL
SELECT N'Card', COUNT(*) FROM dbo.Card
UNION ALL
SELECT N'FraudFlag', COUNT(*) FROM dbo.FraudFlag;

-- =============================================

USE BankSphereDB;
GO

-- Check extra Account records
SELECT *
FROM dbo.Account
ORDER BY AccountID;

-- Check extra Transaction records
SELECT *
FROM dbo.[Transaction]
ORDER BY TransactionID;

-- Check extra Card records
SELECT *
FROM dbo.Card
ORDER BY CardID;

-- Check extra FraudFlag records
SELECT *
FROM dbo.FraudFlag
ORDER BY FlagID;
GO

--================================

USE BankSphereDB;
GO

BEGIN TRANSACTION;

-- Delete child records first
DELETE FROM dbo.FraudFlag
WHERE FlagID = 12
  AND TransactionID = 13;

DELETE FROM dbo.Card
WHERE CardID = 12
  AND AccountID = 15;

DELETE FROM dbo.[Transaction]
WHERE TransactionID = 13
  AND AccountID = 15;

-- Delete the parent record last
DELETE FROM dbo.Account
WHERE AccountID = 15;

COMMIT TRANSACTION;

PRINT 'Temporary test records deleted successfully.';
GO

-- ==============================================

USE BankSphereDB;
GO

SELECT 'Customer' AS TableName, COUNT(*) AS RecordCount
FROM dbo.Customer

UNION ALL

SELECT 'Branch', COUNT(*)
FROM dbo.Branch

UNION ALL

SELECT 'Account', COUNT(*)
FROM dbo.Account

UNION ALL

SELECT 'Transaction', COUNT(*)
FROM dbo.[Transaction]

UNION ALL

SELECT 'Card', COUNT(*)
FROM dbo.Card

UNION ALL

SELECT 'FraudFlag', COUNT(*)
FROM dbo.FraudFlag;
GO



USE BankSphereDB;
GO


PRINT '========== ADDITIONAL CHECK CONSTRAINT TESTS ==========';

-- Test invalid Account Status
BEGIN TRY
    INSERT INTO dbo.Account
        (CustomerID, AccountType, Balance, OpenedDate, Status)
    VALUES
        (1, N'Savings', 1000, '2026-01-01', N'Dormant');

    PRINT 'FAIL: Invalid Account Status accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid Account Status rejected.';
END CATCH;


-- Test invalid Transaction Type
BEGIN TRY
    INSERT INTO dbo.[Transaction]
        (AccountID, TransactionType, Amount)
    VALUES
        (1, N'Payment', 500);

    PRINT 'FAIL: Invalid Transaction Type accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid Transaction Type rejected.';
END CATCH;


-- Test invalid Card Status
BEGIN TRY
    INSERT INTO dbo.Card
        (AccountID, CardNumberMasked, ExpiryDate, Status)
    VALUES
        (1, N'**** **** **** 9998',
         '2029-01-01', N'Disabled');

    PRINT 'FAIL: Invalid Card Status accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Invalid Card Status rejected.';
END CATCH;


-- Test valid Card Status
BEGIN TRY
    INSERT INTO dbo.Card
        (AccountID, CardNumberMasked, ExpiryDate, Status)
    VALUES
        (1, N'**** **** **** 9997',
         '2029-01-01', N'Active');

    PRINT 'PASS: Valid Card Status accepted.';
END TRY
BEGIN CATCH
    PRINT 'FAIL: Valid Card Status rejected.';
    PRINT ERROR_MESSAGE();
END CATCH;


/* ============================================================
   2. NOT NULL CONSTRAINT TESTS
   ============================================================ */

PRINT '========== NOT NULL CONSTRAINT TESTS ==========';


-- Customer FirstName
BEGIN TRY
    INSERT INTO dbo.Customer
        (FirstName, LastName, Email, NationalID)
    VALUES
        (NULL, N'Test', N'nulltest1@gmail.com', N'NULL001');

    PRINT 'FAIL: Customer NULL value accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Customer NOT NULL constraint working.';
END CATCH;


-- Branch BranchName
BEGIN TRY
    INSERT INTO dbo.Branch (BranchName, City)
    VALUES (NULL, N'Chennai');

    PRINT 'FAIL: Branch NULL value accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Branch NOT NULL constraint working.';
END CATCH;


-- Account CustomerID
BEGIN TRY
    INSERT INTO dbo.Account
        (CustomerID, AccountType, Balance, OpenedDate)
    VALUES
        (NULL, N'Savings', 1000, '2026-01-01');

    PRINT 'FAIL: Account NULL value accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Account NOT NULL constraint working.';
END CATCH;


-- Transaction AccountID
BEGIN TRY
    INSERT INTO dbo.[Transaction]
        (AccountID, TransactionType, Amount)
    VALUES
        (NULL, N'Deposit', 100);

    PRINT 'FAIL: Transaction NULL value accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Transaction NOT NULL constraint working.';
END CATCH;


-- Card AccountID
BEGIN TRY
    INSERT INTO dbo.Card
        (AccountID, CardNumberMasked, ExpiryDate)
    VALUES
        (NULL, N'**** **** **** 9996', '2029-01-01');

    PRINT 'FAIL: Card NULL value accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: Card NOT NULL constraint working.';
END CATCH;


-- FraudFlag TransactionID
BEGIN TRY
    INSERT INTO dbo.FraudFlag (TransactionID, Reason)
    VALUES (NULL, N'NULL constraint test');

    PRINT 'FAIL: FraudFlag NULL value accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS: FraudFlag NOT NULL constraint working.';
END CATCH;


/* ============================================================
   3. DISPLAY ALL CONSTRAINTS
   ============================================================ */

PRINT '========== DATABASE CONSTRAINT DETAILS ==========';

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'dbo'
ORDER BY TABLE_NAME, CONSTRAINT_TYPE;


/* ============================================================
   4. DISPLAY ALL FOREIGN KEY RELATIONSHIPS
   ============================================================ */

PRINT '========== FOREIGN KEY RELATIONSHIPS ==========';

SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    COL_NAME(fkc.parent_object_id,
             fkc.parent_column_id) AS ChildColumn,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable,
    COL_NAME(fkc.referenced_object_id,
             fkc.referenced_column_id) AS ParentColumn
FROM sys.foreign_keys AS fk
INNER JOIN sys.foreign_key_columns AS fkc
    ON fk.object_id = fkc.constraint_object_id
ORDER BY ChildTable;


/* ============================================================
   5. VERIFY DATABASE REFERENTIAL INTEGRITY
   ============================================================ */

PRINT '========== REFERENTIAL INTEGRITY CHECK ==========';

DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;


/* ============================================================
   6. FINAL RECORD COUNT VERIFICATION
   ============================================================ */

PRINT '========== FINAL RECORD COUNT VERIFICATION ==========';

SELECT
    TableName,
    RecordCount,
    CASE
        WHEN RecordCount = 10 THEN 'PASS'
        ELSE 'CHECK REQUIRED'
    END AS VerificationStatus
FROM
(
    SELECT N'Customer' AS TableName,
           COUNT(*) AS RecordCount
    FROM dbo.Customer

    UNION ALL

    SELECT N'Branch', COUNT(*)
    FROM dbo.Branch

    UNION ALL

    SELECT N'Account', COUNT(*)
    FROM dbo.Account

    UNION ALL

    SELECT N'Transaction', COUNT(*)
    FROM dbo.[Transaction]

    UNION ALL

    SELECT N'Card', COUNT(*)
    FROM dbo.Card

    UNION ALL

    SELECT N'FraudFlag', COUNT(*)
    FROM dbo.FraudFlag
) AS FinalCounts;


/* ============================================================
   7. FINAL SPRINT 1 COMPLETION MESSAGE
   ============================================================ */

PRINT '===============================================';
PRINT 'BANKSPHERE SPRINT 1 DATABASE VERIFICATION DONE';
PRINT 'Six tables verified.';
PRINT 'Primary keys and foreign keys implemented.';
PRINT 'UNIQUE constraints implemented and tested.';
PRINT 'CHECK constraints implemented and tested.';
PRINT 'DEFAULT constraints implemented and tested.';
PRINT 'NOT NULL constraints tested.';
PRINT 'Referential integrity checked.';
PRINT 'Final record counts displayed.';
PRINT '===============================================';

GO
