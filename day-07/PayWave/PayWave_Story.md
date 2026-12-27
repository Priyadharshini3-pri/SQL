# PayWave – Business Story

## 1. Introduction

PayWave is a digital wallet service operating in Chennai, Tamil Nadu.

It allows users to:
- Pay merchants using QR codes.
- Send money to friends.
- Pay bills.
- Recharge mobile phones.

The Chennai region launched in 2024. This project focuses on analysing its 2025 payment data using MySQL 8.

## 2. Business Background

PayWave works with five partner banks:

1. Kaveri
2. Deccan
3. Coastal
4. Sahyadri
5. Vindhya

The company earns revenue through Merchant Discount Rate (MDR) charged on eligible merchant payments.

It also runs cashback campaigns to attract new users and retain existing users.

In 2025, PayWave operated five campaigns, including the FIRST100 Welcome Bonus in May 2025.

## 3. Current Business Problems

PayWave currently faces several problems:

- Payment reports are managed using Excel exports.
- Refund information is maintained separately.
- Campaign performance is measured mainly through sign-ups.
- Partner bank payment failures are noticed late.
- Duplicate postings and inconsistent master data affect reporting accuracy.
- Unusual merchant refund activity is not identified quickly.

## 4. Database Tables

The PayWave database contains five main tables:

| Table | Purpose |
|---|---|
| merchants | Stores merchant information |
| campaigns | Stores campaign details |
| users | Stores registered user information |
| transactions | Stores payment attempts |
| refunds | Stores processed refund details |

Database name: `paywave`

## 5. Business Objectives

The company wants to:

1. Create and load the PayWave database.
2. Identify data quality issues.
3. Calculate important business KPIs.
4. Analyse merchant performance.
5. Measure partner bank reliability.
6. Evaluate campaign performance.
7. Answer management's business questions.
8. Create reusable SQL reporting views.

## 6. Key Business Questions

Management wants answers to these seven questions:

| ID | Business Question |
|---|---|
| Q1 | Which merchant has an unusual number of refunds? |
| Q2 | Which partner bank experienced a higher payment failure rate, and during which week? |
| Q3 | Are FIRST100 campaign users still active after 31–60 days? |
| Q4 | Which merchant categories and merchants generate the highest GMV and MDR revenue? |
| Q5 | How did monthly active users and GMV change throughout 2025? |
| Q6 | How much cashback did each campaign cost compared with the GMV it generated? |
| Q7 | What data quality issues exist, and how many records are affected? |

## 7. Important Business Metrics

- **GMV:** Total value of successful transactions.
- **Success Rate:** Successful transactions divided by all transactions.
- **MAU:** Monthly Active Users.
- **Average Ticket:** GMV divided by successful transactions.
- **Refund Rate:** Refunds divided by successful merchant payments.
- **MDR Revenue:** Revenue earned from merchant discount rates.
- **Cashback Cost:** Total cashback given on successful transactions.
- **60-Day Retention:** Measures whether users return and make payments 31–60 days after signing up.

## 8. My Learning Outcomes

Through this project, I aim to learn:

- Designing relational database tables.
- Creating primary keys and foreign keys.
- Loading datasets into MySQL.
- Performing data quality checks.
- Writing SQL JOIN and GROUP BY queries.
- Calculating business KPIs.
- Using window functions such as DENSE_RANK, LAG and SUM OVER.
- Creating SQL views.
- Answering real-world business questions using SQL.

## Conclusion

The PayWave project helps me understand how SQL can transform raw digital payment data into meaningful business insights.

By analysing transactions, merchants, refunds, users and campaigns, I can help management make better decisions about business growth, payment reliability and merchant risk.