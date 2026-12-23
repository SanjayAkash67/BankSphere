# Sprint 1 - S1-T2: Entity Relationship Diagram

## 1. Objective
To design an Entity Relationship Diagram (ERD) for
the BankSphere banking management system.

## 2. Database
- Database Name: BankSphereDB
- Database: Microsoft SQL Server

## 3. Entities

1. Customer
2. Account
3. Transaction
4. Branch
5. Card
6. FraudFlag

## 4. Relationships

| Parent Entity | Child Entity | Relationship |
|---|---|---|
| Customer | Account | One-to-Many |
| Account | Transaction | One-to-Many |
| Account | Card | One-to-Many |
| Transaction | FraudFlag | One-to-Many |

## 5. Primary Keys

- Customer: CustomerID
- Account: AccountID
- Transaction: TransactionID
- Branch: BranchID
- Card: CardID
- FraudFlag: FlagID

## 6. Foreign Keys

- Account.CustomerID references Customer.CustomerID
- Transaction.AccountID references Account.AccountID
- Card.AccountID references Account.AccountID
- FraudFlag.TransactionID references Transaction.TransactionID

## 7. Design Notes

- Branch is an independent entity.
- RelatedAccountID in Transaction is nullable.
- No foreign key is defined for RelatedAccountID.
- Primary and foreign keys maintain entity relationships.

## 8. Outcome

The ER diagram was created using SQL Server Management
Studio Database Diagrams.

All six entities and four required relationships
are represented in the diagram.

Status: Completed.