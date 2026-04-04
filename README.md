# 📊 AWS Data Visualization Pipeline

![AWS](https://img.shields.io/badge/AWS-Cloud-orange?logo=amazonaws)
![DynamoDB](https://img.shields.io/badge/DynamoDB-NoSQL-4053D6?logo=amazondynamodb)
![Athena](https://img.shields.io/badge/Athena-SQL-232F3E?logo=amazonwebservices)
![QuickSight](https://img.shields.io/badge/QuickSight-BI-FF9900?logo=amazonwebservices)
![Lambda](https://img.shields.io/badge/Lambda-Serverless-FF9900?logo=awslambda)
![S3](https://img.shields.io/badge/S3-Storage-569A31?logo=amazons3)
![Glue](https://img.shields.io/badge/Glue-ETL-232F3E?logo=amazonwebservices)

An end-to-end data visualization project that stores task data in **Amazon DynamoDB**, queries it through **Amazon Athena** using a federated connector, and visualizes the results in **Amazon QuickSight**.

---

## 🏗️ Architecture

![Architecture Diagram](docs/architecture-diagram.png)

**Data Flow:**

1. Task data is stored in a DynamoDB table (`MyTasksTable`).
2. Athena connects to DynamoDB through a **Federated Query Connector** — a Lambda function auto-provisioned by AWS.
3. AWS Glue provides schema metadata so Athena can interpret DynamoDB's structure.
4. An S3 bucket serves as a **spill location** for query results exceeding Lambda's 6 MB response limit.
5. QuickSight connects to Athena as a data source and renders interactive visualizations.

---

## 📸 Dashboard

![QuickSight Dashboard](docs/quicksight-dashboard.png)

| DynamoDB Table | Athena Query |
|---|---|
| ![DynamoDB](docs/dynamodb-table.png) | ![Athena](docs/athena-query-result.png) |

| Lambda Connector | IAM Role |
|---|---|
| ![Lambda](docs/lambda-connector.png) | ![IAM](docs/iam-aws-quicksight-service-role-v0.png) |

---

## 📋 Table of Contents

- [Overview](#overview)
- [Technologies Used](#technologies-used)
- [Project Structure](#project-structure)
- [DynamoDB Table Schema](#dynamodb-table-schema)
- [Step-by-Step Guide](#step-by-step-guide)
- [Visualizations](#visualizations)
- [IAM Policies Summary](#iam-policies-summary)
- [Estimated Cost](#estimated-cost)
- [QuickSight Account Cancellation](#quicksight-account-cancellation)
- [Cleanup](#cleanup)

---

## Overview

This project demonstrates how to:

- Store task data in a **NoSQL database (DynamoDB)**
- Query DynamoDB with **SQL via Athena** using a federated connector
- Bridge the gap between Athena and DynamoDB with **Lambda + Glue + S3**
- Visualize data with interactive charts and tables in **Amazon QuickSight**
- Observe **real-time data updates** reflected in the dashboard

---

## Technologies Used

| Tool / Service | Purpose |
|---|---|
| Amazon DynamoDB | NoSQL database to store task records |
| Amazon Athena | SQL query engine for DynamoDB via federated queries |
| AWS Lambda | Auto-provisioned connector translating SQL to DynamoDB API calls |
| AWS Glue | Schema/metadata catalog for Athena |
| Amazon S3 | Spill location for large query results & Athena query output |
| Amazon QuickSight | Business intelligence service for dashboards and visualizations |
| AWS IAM | Permissions and roles for cross-service communication |

---

## Project Structure

```
aws-data-visualization-pipeline/
├── data/
│   ├── sample-live-update-task.json     # Sample item for live update demo (Part 8)
│   └── tasks.json                       # 10 sample task items (DynamoDB JSON format)
├── docs/
│   ├── architecture-diagram.png         # Infrastructure architecture diagram
│   ├── athena-query-result.png          # Athena SQL query result
│   ├── dynamodb-table.png               # DynamoDB table with task items
│   ├── iam-aws-quicksight-service-role-v0.png  # IAM role and attached policies
│   ├── lambda-connector.png             # Lambda connector function
│   └── quicksight-dashboard.png         # QuickSight dashboard with charts
├── iam-policies/
│   ├── quicksight-glue-read-access.json # Glue metadata read access for QuickSight
│   ├── quicksight-iam-read-access.json  # IAM read access for QuickSight
│   ├── quicksight-invoke-lambda.json    # Allow QuickSight to invoke the connector Lambda
│   ├── quicksight-s3-full-access.json   # S3 read/write access for QuickSight
│   └── quicksight-s3-spill.json         # Allow QuickSight to read the spill bucket
└── README.md
```

---

## DynamoDB Table Schema

**Table Name:** `MyTasksTable`

| Attribute | Type | Description |
|---|---|---|
| `TaskID` | String (Partition Key) | Unique task identifier |
| `Category` | String (Sort Key) | Task category (Work, Personal, Health, etc.) |
| `TaskName` | String | Description of the task |
| `CompletionStatus` | Boolean | `true` = completed, `false` = pending |
| `CreatedDate` | String (ISO 8601) | When the task was created |
| `CompletionDate` | String (ISO 8601) | When the task was completed (only if completed) |

---

## Step-by-Step Guide

| Part | Title | Description |
|---|---|---|
| 1 | **QuickSight Account Setup** | Create and configure an Amazon QuickSight account |
| 2 | **DynamoDB Table & Data** | Create `MyTasksTable` and insert 10 sample task items |
| 3 | **Athena + DynamoDB Connector** | Set up the federated query connector (Lambda + S3 + Glue) |
| 4 | **Query Data via Athena** | Validate the connection by running SQL queries against DynamoDB |
| 5 | **IAM Permissions** | Grant QuickSight the required permissions (Lambda invoke, S3, Glue, IAM) |
| 6 | **QuickSight Data Source** | Connect QuickSight to Athena and create a dataset |
| 7 | **Visualizations** | Build a Donut Chart, Horizontal Bar Chart, and a Table |
| 8 | **Live Data Update** | Add a new task in DynamoDB and verify it appears in QuickSight |
| 9 | **Cleanup** | Delete all resources and cancel QuickSight subscription |

---

## Visualizations

| Chart Type | Description |
|---|---|
| **Donut Chart** | Completed vs. pending task ratio |
| **Horizontal Bar Chart** | Task count by category |
| **Table** | Full task list with name, category, date, and status |

---

## IAM Policies Summary

The QuickSight service role (`aws-quicksight-service-role-v0`) requires these policies:

| Policy Name | Type | Purpose |
|---|---|---|
| `AmazonAthenaFullAccess` | AWS Managed | Run Athena queries |
| `AmazonQuickSightAthenaAccess` | AWS Managed | QuickSight-Athena integration (auto-created) |
| `quicksight-invoke-lambda` | Inline | Invoke the Athena-DynamoDB connector Lambda |
| `quicksight-s3-spill` | Inline | Read from the spill location bucket |
| `quicksight-s3-full-access` | Inline | General S3 access for QuickSight |
| `quicksight-iam-read-access` | Inline | List and read IAM resources |
| `quicksight-glue-read-access` | Inline | Read Glue databases and table metadata |

> Replace `<REGION>`, `<ACCOUNT_ID>`, and `<YOUR_SPILL_BUCKET_NAME>` placeholders in the policy JSON files with your own values before applying.

---

## Estimated Cost

| Service | Pricing Note |
|---|---|
| DynamoDB | Always Free Tier: 25 WCU + 25 RCU + 25 GB storage/month. This project uses minimal capacity — **$0.00** |
| Athena | $5.00 per TB scanned (10 MB minimum per query). Federated queries also incur Lambda invocation costs. For this dataset — **< $0.01** |
| S3 | $0.023/GB/month + request fees. 5 GB free under Free Tier — **$0.00** |
| Lambda | $0.20 per 1M requests. 1M requests/month free under Free Tier — **$0.00** |
| Glue | Metadata catalog operations are free — **$0.00** |
| QuickSight | **30-day free trial (4 authors)**. After trial: $24/month per author (month-to-month) or $18/month (annual) — **$0.00 during trial** |

> ⚠️ **QuickSight will automatically start charging $24/month per author after the 30-day trial.** Always delete your QuickSight account before the trial ends. See [QuickSight Account Cancellation](#quicksight-account-cancellation) below.

> 📌 **Disclaimer:** Pricing information is based on publicly available AWS documentation as of January 2025 and may change at any time. Always verify current rates on the official AWS pricing pages before provisioning resources: [DynamoDB](https://aws.amazon.com/dynamodb/pricing/) · [Athena](https://aws.amazon.com/athena/pricing/) · [S3](https://aws.amazon.com/s3/pricing/) · [Lambda](https://aws.amazon.com/lambda/pricing/) · [QuickSight](https://aws.amazon.com/quicksight/pricing/)

---

## QuickSight Account Cancellation

This is the **most critical cleanup step**. If you skip it, AWS will charge you **$24/month per author** after the 30-day trial ends.

### Steps to Cancel

1. Go to **AWS Console → QuickSight**
2. Click your **profile icon** (top-right corner) → **Manage QuickSight**
3. In the left menu, click **Account settings**
4. Scroll to the **Account termination** section and click **Manage**
5. Toggle off **Account termination protection** (this is enabled by default to prevent accidental deletion)
6. Type `confirm` in the confirmation field
7. Click **Delete account**

### What Gets Deleted

Deleting your QuickSight account is **immediate and irreversible**. It permanently removes:

- All dashboards, analyses, and datasets across **all AWS regions**
- All QuickSight users (authors, readers, admins)
- All data sources and SPICE datasets

> Your AWS account itself is **not** affected — only the QuickSight subscription is removed.

### Alternative: Direct Unsubscribe URL

If you cannot access the QuickSight console, you can use this direct link to unsubscribe:

```
https://us-east-1.quicksight.aws.amazon.com/sn/console/unsubscribe
```

This works regardless of which AWS region you used for QuickSight.

### Can I Re-subscribe Later?

Yes. After deleting your account, you can create a new QuickSight account after approximately **15 minutes**. However, all previous data will be gone permanently.

---

## Cleanup

Delete resources in this order to avoid unexpected charges:

```bash
# Cleanup order:
# 1. Athena data source (mydynamodb)
# 2. S3 buckets (spill location + Athena query results)
# 3. DynamoDB table (MyTasksTable)
# 4. Glue connection (athenafederatedcatalog_mydynamodb)
# 5. IAM role (aws-quicksight-service-role-v0)
# 6. QuickSight account (MOST IMPORTANT — see section above)
```

| Resource | Action |
|---|---|
| Athena data source | Delete `mydynamodb` from Data sources and catalogs |
| Lambda function | Auto-deleted when Athena data source is removed |
| S3 buckets | Empty and delete: spill bucket + `aws-athena-query-results-*` bucket |
| DynamoDB table | Delete `MyTasksTable` |
| Glue connection | Delete `athenafederatedcatalog_mydynamodb` from Data connections |
| IAM role | Delete `aws-quicksight-service-role-v0` and all attached policies |
| **QuickSight account** | **Delete subscription to avoid $24/month charges** |

> ⚠️ **Always delete resources after you're done** to avoid unexpected charges.

---

## 📌 Notes

- This project is for learning purposes
- Never commit AWS credentials or account IDs to GitHub
- Store sensitive values (passwords, ARNs, account IDs) outside of version control
- For production use, consider using AWS Secrets Manager and infrastructure-as-code tools

---

## License

MIT
