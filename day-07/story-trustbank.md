# TrustBank – Business Story

## 1. Introduction

TrustBank is a South Indian bank founded in 1998 in Chennai. It operates through 12 branches.

In mid-2024, the bank moved its data into a MySQL database because its earlier Excel reports were inconsistent and difficult to manage.

The bank uses SQL to organize customer, account, transaction, loan, and card information.

## 2. A Customer's Journey

Let's understand how TrustBank stores information using an example customer named Priya.

1. **Branch:** Priya visits a TrustBank branch. The branch details are stored in the `branches` table.
2. **Customer:** Her personal details are stored in the `customers` table.
3. **Accounts:** She opens a Savings Account and a Fixed Deposit. Each account is stored as a separate row in the `accounts` table.
4. **Transactions:** Every time she deposits or withdraws money, the transaction is recorded in the `transactions` table.
5. **Loan:** If she takes a personal loan, its details are stored in the `loans` table.
6. **Cards:** If she receives a debit card and a credit card, their details are stored in the `cards` table.

This example shows how one customer's information can be connected across multiple tables.

## 3. TrustBank Database Tables

The TrustBank database contains six main tables:

| Table | Purpose |
|---|---|
| branches | Stores bank branch details |
| customers | Stores customer information |
| accounts | Stores customer bank account details |
| transactions | Stores money movement records |
| loans | Stores customer loan details |
| cards | Stores debit and credit card details |

## 4. Relationships Between Tables

The tables are connected using primary keys and foreign keys.

- One branch can have multiple accounts.
- One branch can have multiple loans.
- One customer can have multiple accounts.
- One customer can have multiple loans.
- One customer can have multiple cards.
- One account can have multiple transactions.
- An account can be linked to a debit card.

These relationships help the bank retrieve related information using SQL JOIN queries.

## 5. Data Quality Problems

The bank's data may contain several quality issues:

- Old or inconsistent channel codes.
- Different spellings for the same city, such as Bangalore and Bengaluru.
- Duplicate customer records with the same PAN.
- Overdue loans that are not correctly marked as NPA.
- Zero or negative transaction amounts.
- Transaction dates in the future.

These issues should be identified and corrected before performing reliable analysis.

## 6. Business Questions

TrustBank's management wants to use its data to answer important questions.

| Department | Business Question |
|---|---|
| CFO | What percentage of deposits comes from CASA accounts? |
| CRO | Which branches have higher NPA levels? |
| Head of Retail | How many customer accounts are inactive? |
| CEO | How is UPI adoption performing across branches? |

## 7. What I Learned

- A real business stores information in multiple related tables.
- Primary keys uniquely identify records.
- Foreign keys connect related tables.
- One-to-many relationships are common in banking databases.
- SQL JOIN helps combine data from multiple tables.
- Data quality is important for accurate business decisions.

## Conclusion

The TrustBank example helped me understand how a real banking system organizes customer information, accounts, transactions, loans, and cards using a relational database.