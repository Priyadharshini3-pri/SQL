# SQL Foundations

## 1. What is SQL?

SQL stands for Structured Query Language.

It is used to communicate with relational databases to store, retrieve, update and delete data.

## 2. What is a Database?

A database is an organized collection of data.

Example: A bank database stores customer details, account information, transactions and loan details.

## 3. What is a Table?

A table stores data in rows and columns.

- Rows represent records.
- Columns represent attributes.

## 4. Types of SQL Commands

| Command | Purpose |
|---|---|
| CREATE | Creates database objects |
| INSERT | Adds new records |
| SELECT | Retrieves records |
| UPDATE | Modifies existing records |
| DELETE | Deletes records |
| ALTER | Changes table structure |
| DROP | Removes database objects |

## 5. Primary Key

A Primary Key uniquely identifies each record in a table.

Example: CustomerID.

A primary key cannot contain duplicate or NULL values.

## 6. Foreign Key

A Foreign Key connects one table to another table.

Example: CustomerID in the Accounts table can reference CustomerID in the Customers table.

## 7. Relationships

- One-to-One: One record is related to one record.
- One-to-Many: One record is related to multiple records.
- Many-to-Many: Multiple records are related to multiple records.

## 8. Database Normalization

Normalization organizes database tables to reduce duplicate data and improve data consistency.

## 9. Fact Table

A Fact Table stores measurable business events.

Example: Transactions and sales.

## 10. Dimension Table

A Dimension Table stores descriptive information.

Example: Customers, Products and Branches.

## 11. Data Quality

Data quality means ensuring that data is accurate, complete and consistent.

Common data quality issues:
- Duplicate records
- Missing values
- Incorrect data types
- Inconsistent spelling
- Invalid dates
- Incorrect amounts

## 12. SQL Joins

Joins combine data from multiple tables.

| Join | Purpose |
|---|---|
| INNER JOIN | Returns matching records |
| LEFT JOIN | Returns all records from the left table and matching records from the right |
| RIGHT JOIN | Returns all records from the right table and matching records from the left |
| FULL JOIN | Returns matching and non-matching records from both tables |

## Learning Outcome

I learned the basic SQL concepts, database structure, keys, relationships, normalization and data quality. These concepts help me understand and analyse real-world databases.