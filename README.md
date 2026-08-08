# AWS YT Data Engineer

An end-to-end **AWS Data Engineering pipeline** that fetches stock market data from the **Yahoo Finance API**, securely retrieves API credentials from **AWS Secrets Manager**, containerizes the application using **Docker**, stores the Docker image in **Amazon ECR**, and executes the pipeline using **AWS Batch**.

The pipeline stores raw and transformed stock data in **Amazon S3** and provides failure notifications through **Amazon CloudWatch/EventBridge and Amazon SNS**.

---

## 📋 Table of Contents

- [Overview](#-overview)
- [Architecture](#-architecture)
- [AWS Services Used](#-aws-services-used)
- [Data Flow](#-data-flow)
- [Project Structure](#-project-structure)
- [Prerequisites](#-prerequisites)
- [AWS Configuration](#-aws-configuration)
- [IAM Permissions](#-iam-permissions)
- [AWS Secrets Manager](#-aws-secrets-manager)
- [Amazon S3](#-amazon-s3)
- [Docker](#-docker)
- [Amazon ECR](#-amazon-ecr)
- [AWS Batch](#-aws-batch)
- [Failure Notification](#-failure-notification)
- [Environment Variables](#-environment-variables)
- [Run Locally](#-run-locally)
- [Run with Docker](#-run-with-docker)
- [Production Workflow](#-production-workflow)
- [Data Transformation](#-data-transformation)
- [Future Improvements](#-future-improvements)
- [Security Considerations](#-security-considerations)
- [License](#-license)

---

# 🧭 Overview

This project demonstrates an end-to-end **cloud-based data engineering pipeline on AWS**.

The pipeline fetches stock market data from the Yahoo Finance API and processes it through a containerized ETL workflow.

### Pipeline

```text
Yahoo Finance API
        │
        ▼
   index.py
   Ingestion
        │
        ▼
     Amazon S3
      raw/
        │
        ▼
  transform.py
  Transformation
        │
        ▼
     Amazon S3
  transformed/
```

The application is packaged using Docker:

```text
Python Application
        │
        ▼
    Dockerfile
        │
        ▼
   Docker Image
        │
        ▼
     Amazon ECR
        │
        ▼
    AWS Batch
        │
        ▼
   Run Container
```

AWS Secrets Manager is used to securely store the Yahoo Finance API key.

AWS Batch job failures can trigger CloudWatch/EventBridge events, which send notifications through Amazon SNS.

---

# 🏗️ Architecture

```text
                         ┌──────────────────────┐
                         │      Terminal        │
                         │        CLI           │
                         └──────────┬───────────┘
                                    │
                                    ▼
                    ┌─────────────────────────────┐
                    │       Python Scripts        │
                    │                             │
                    │          index.py            │
                    │        transform.py          │
                    └─────────────┬───────────────┘
                                  │
                                  ▼
                         ┌─────────────────┐
                         │     Docker      │
                         │   Docker Image  │
                         └────────┬────────┘
                                  │
                                  ▼
                         ┌─────────────────┐
                         │     AWS ECR     │
                         │                 │
                         │ stock-data-     │
                         │ ingestion       │
                         └────────┬────────┘
                                  │
                                  ▼
                         ┌─────────────────┐
                         │    AWS Batch    │
                         │                 │
                         │    Batch Job    │
                         └───────┬─┬───────┘
                                 │ │
                    ┌────────────┘ └─────────────┐
                    │                            │
                    ▼                            ▼
          ┌──────────────────┐          ┌──────────────────┐
          │ AWS Secrets      │          │ Yahoo Finance    │
          │ Manager          │          │ API              │
          │                  │          │                  │
          │ API Key          │          │ Stock Data       │
          └──────────────────┘          └────────┬─────────┘
                                                 │
                                                 ▼
                                        ┌──────────────────┐
                                        │    Amazon S3     │
                                        │                  │
                                        │      raw/        │
                                        └────────┬─────────┘
                                                 │
                                                 ▼
                                        ┌──────────────────┐
                                        │   transform.py   │
                                        │                  │
                                        │ Data Cleaning &  │
                                        │ Transformation   │
                                        └────────┬─────────┘
                                                 │
                                                 ▼
                                        ┌──────────────────┐
                                        │    Amazon S3     │
                                        │                  │
                                        │   transformed/   │
                                        └──────────────────┘


                    FAILURE NOTIFICATION

                    AWS Batch Job Failure
                              │
                              ▼
                    CloudWatch / EventBridge
                              │
                              ▼
                         SNS Topic
                              │
                              ▼
                         Email Alert
```

---

# ☁️ AWS Services Used

| AWS Service | Purpose |
|---|---|
| **Amazon S3** | Stores raw and transformed stock data |
| **Amazon ECR** | Stores the Docker container image |
| **AWS Batch** | Executes the containerized ETL workload |
| **AWS Secrets Manager** | Securely stores the Yahoo Finance API key |
| **AWS IAM** | Controls permissions for AWS services |
| **Amazon CloudWatch** | Monitoring and logging |
| **Amazon EventBridge** | Detects AWS Batch job state changes |
| **Amazon SNS** | Sends failure notifications |
| **Yahoo Finance API** | Provides stock market data |
| **Docker** | Containerizes the Python application |

---

# 🔄 Data Flow

The pipeline follows an ETL architecture.

## 1. Extract

`index.py` calls the Yahoo Finance API.

```text
Yahoo Finance API
        │
        ▼
     index.py
```

The API credentials are retrieved securely from AWS Secrets Manager.

```text
AWS Secrets Manager
        │
        │ API Key
        ▼
     index.py
```

---

## 2. Load Raw Data

The original API response is stored in Amazon S3.

```text
index.py
   │
   ▼
S3
└── raw/
```

Example:

```text
s3://finace-stock-data-dea/raw/stock_data_2026-08-08_16-00-00.json
```

---

## 3. Transform

`transform.py` reads the latest raw file.

```text
S3 raw/
    │
    ▼
transform.py
```

The script extracts the required fields and creates a cleaner structure.

---

## 4. Load Transformed Data

The transformed data is written back to S3.

```text
transform.py
      │
      ▼
S3
└── transformed/
```

Example:

```text
s3://finace-stock-data-dea/transformed/transformed_stock_data_2026-08-08_16-00-00.json
```

---

# 📂 Project Structure

```text
AWS YT Data Engineer/
│
├── Dockerfile
├── index.py
├── transform.py
└── README.md
```

---

# 🐍 `index.py` — Data Ingestion

The `index.py` script is responsible for extracting stock market data.

### Main responsibilities

- Retrieve API key from AWS Secrets Manager
- Call Yahoo Finance API
- Fetch stock information
- Handle API failures and retries
- Write raw API response to Amazon S3

### Main functions

```text
fetch_secret()
```

Retrieves the Yahoo Finance API key from AWS Secrets Manager.

```text
fetch_stock_details()
```

Calls the Yahoo Finance API and retrieves stock information.

```text
write_to_s3()
```

Stores the raw API response in Amazon S3.

---

# 🔄 `transform.py` — Data Transformation

The `transform.py` script performs the transformation stage.

### Main responsibilities

- Read the latest raw S3 object
- Extract stock records
- Select relevant fields
- Rename fields
- Create structured output
- Write transformed data back to S3

### Main functions

```text
read_from_s3()
```

Reads the most recently modified raw file from S3.

```text
transform_data()
```

Transforms the raw stock data.

```text
write_to_s3()
```

Writes transformed data to the S3 `transformed/` prefix.

---

# 📊 Data Transformation

The raw Yahoo Finance response contains many fields.

The project extracts important fields such as:

```text
symbol
longName
currency
regularMarketPrice
regularMarketDayLow
regularMarketDayHigh
```

These are transformed into:

```json
{
  "company_id": "AAPL",
  "company_name": "Apple Inc.",
  "currency": "USD",
  "current_price": 200.50,
  "day_low": 198.20,
  "day_high": 202.10
}
```

### Final schema

| Field | Description |
|---|---|
| `company_id` | Stock ticker symbol |
| `company_name` | Company name |
| `currency` | Currency of stock price |
| `current_price` | Current market price |
| `day_low` | Lowest price during the trading day |
| `day_high` | Highest price during the trading day |

---

# 🔐 AWS Secrets Manager

The Yahoo Finance API key is stored in AWS Secrets Manager instead of being hardcoded in the source code.

### Example secret

```text
Secret Name:
Yahoo_Finance_Api
```

Example value:

```text
Yahoo_finance_api_key = <your-api-key>
```

The application retrieves the secret at runtime.

### Why Secrets Manager?

Instead of doing this:

```python
api_key = "my-secret-api-key"
```

the application uses:

```text
AWS Secrets Manager
        │
        ▼
Retrieve API Key
        │
        ▼
Python Application
```

This prevents API credentials from being directly stored in the source code.

---

# 🪣 Amazon S3

Amazon S3 is used as the storage layer for the pipeline.

Example bucket:

```text
finace-stock-data-dea
```

The bucket contains two main prefixes:

```text
finace-stock-data-dea/
│
├── raw/
│
└── transformed/
```

## Raw Data

The raw API response is stored under:

```text
raw/
```

Example:

```text
s3://finace-stock-data-dea/raw/stock_data_2026-08-08_16-00-00.json
```

## Transformed Data

The cleaned data is stored under:

```text
transformed/
```

Example:

```text
s3://finace-stock-data-dea/transformed/transformed_stock_data_2026-08-08_16-00-00.json
```

---

# 🐳 Docker

Docker is used to package the entire Python application into a portable container image.

The Docker image contains:

```text
Docker Image
│
├── Python
├── boto3
├── requests
├── index.py
└── transform.py
```

## Dockerfile

```dockerfile
FROM python:3.8-slim

RUN pip install boto3 requests

WORKDIR /app

COPY index.py .
COPY transform.py .

CMD ["sh", "-c", "python index.py && python transform.py"]
```

### Dockerfile explanation

#### Base image

```dockerfile
FROM python:3.8-slim
```

Provides a lightweight Python environment.

#### Install dependencies

```dockerfile
RUN pip install boto3 requests
```

Installs the Python libraries required by the application.

#### Working directory

```dockerfile
WORKDIR /app
```

Sets `/app` as the working directory inside the container.

#### Copy application code

```dockerfile
COPY index.py .
COPY transform.py .
```

Copies the Python scripts into the Docker image.

#### Start the pipeline

```dockerfile
CMD ["sh", "-c", "python index.py && python transform.py"]
```

Runs:

```text
index.py
   ↓
transform.py
```

The transformation script runs only if the ingestion script completes successfully.

---

# 📦 Amazon ECR

Amazon Elastic Container Registry (ECR) is used to store the Docker image.

Repository:

```text
stock-data-ingestion
```

AWS Region:

```text
ap-south-1
```

Mumbai region.

## Create ECR Repository

```bash
aws ecr create-repository \
    --repository-name stock-data-ingestion \
    --region ap-south-1
```

## Login to ECR

```bash
aws ecr get-login-password \
    --region ap-south-1 | \
docker login \
    --username AWS \
    --password-stdin \
    604951794121.dkr.ecr.ap-south-1.amazonaws.com
```

Expected output:

```text
Login Succeeded
```

## Build Docker Image

```bash
docker build -t stock-data-ingestion .
```

## Tag Docker Image

```bash
docker tag stock-data-ingestion:latest \
604951794121.dkr.ecr.ap-south-1.amazonaws.com/stock-data-ingestion:latest
```

## Push Docker Image

```bash
docker push \
604951794121.dkr.ecr.ap-south-1.amazonaws.com/stock-data-ingestion:latest
```

After pushing, the image is available in:

```text
Amazon ECR
└── stock-data-ingestion
    └── latest
```

> **Note:** Replace the AWS account ID and repository URI with the values from your own AWS account if they differ.

---

# ⚙️ AWS Batch

AWS Batch is responsible for executing the Docker container.

Instead of running the application manually on a local computer, AWS Batch runs the container in AWS.

### Execution flow

```text
AWS Batch
    │
    ▼
Pull Docker Image
    │
    ▼
Amazon ECR
    │
    ▼
Start Container
    │
    ▼
index.py
    │
    ▼
Fetch Stock Data
    │
    ▼
S3 raw/
    │
    ▼
transform.py
    │
    ▼
S3 transformed/
```

## AWS Batch Components

The Batch environment generally contains:

```text
AWS Batch
│
├── Compute Environment
│
├── Job Queue
│
└── Job Definition
```

### Compute Environment

Provides the compute resources required to execute the job.

### Job Queue

Determines which jobs should be executed.

### Job Definition

Defines how the container should run.

The job definition specifies things such as:

- Docker image
- CPU
- Memory
- IAM role
- Environment variables
- Retry configuration
- Logging configuration

---

# 🔑 AWS Batch IAM Role

AWS Batch needs permissions to access AWS resources.

The Batch execution role can provide access to:

```text
AWS Batch
    │
    ├── Amazon ECR
    │       └── Pull Docker image
    │
    ├── Amazon S3
    │       ├── Read raw data
    │       └── Write transformed data
    │
    └── AWS Secrets Manager
            └── Read API key
```

Permissions should follow the **principle of least privilege**.

---

# 🚨 Failure Notification

The architecture includes a failure notification mechanism.

If the AWS Batch job fails:

```text
AWS Batch
    │
    │ Job Failed
    ▼
CloudWatch / EventBridge
    │
    ▼
SNS Topic
    │
    ▼
Email
```

## Example Failure Scenarios

Notifications can be triggered when:

- Docker container fails
- Python application crashes
- API request fails
- S3 permission fails
- Secrets Manager permission fails
- AWS Batch job fails
- Infrastructure errors occur

## Notification Flow

```text
AWS Batch Job
      │
      ▼
Job Status = FAILED
      │
      ▼
EventBridge / CloudWatch
      │
      ▼
SNS Topic
      │
      ▼
Email Notification
```

This allows the pipeline owner to know when a production job fails.

---

# 🔧 Prerequisites

Before running the project, install:

- Python 3.8+
- Docker
- AWS CLI
- AWS account
- Yahoo Finance API access
- Amazon S3
- AWS Secrets Manager
- Amazon ECR
- AWS Batch

---

# ⚙️ AWS Configuration

Configure the AWS CLI:

```bash
aws configure
```

Provide:

```text
AWS Access Key ID
AWS Secret Access Key
Default region name
Output format
```

For this project, the AWS region is:

```text
ap-south-1
```

which represents the **Mumbai AWS region**.

---

# 🔐 IAM Permissions

The IAM user or role running the pipeline requires appropriate permissions.

Typical permissions include:

### S3

```text
s3:GetObject
s3:PutObject
s3:ListBucket
```

### Secrets Manager

```text
secretsmanager:GetSecretValue
```

### ECR

For pushing images from the local machine:

```text
ecr:GetAuthorizationToken
ecr:BatchCheckLayerAvailability
ecr:CompleteLayerUpload
ecr:InitiateLayerUpload
ecr:PutImage
ecr:UploadLayerPart
```

### AWS Batch

Permissions required depend on how the Batch environment and job are configured.

---

# 🌎 Environment Variables

The application uses environment variables for configuration.

| Variable | Default | Description |
|---|---|---|
| `SECRET_NAME` | `Yahoo_Finance_Api` | Secrets Manager secret name |
| `S3_BUCKET` | `finace-stock-data-dea` | S3 bucket for raw data |
| `STOCK_SYMBOLS` | `AAPL,MSFT,GOOGL` | Comma-separated stock symbols |
| `RAW_BUCKET` | `finace-stock-data-dea` | Bucket containing raw data |
| `TRANSFORMED_BUCKET` | `finace-stock-data-dea` | Bucket for transformed data |
| `RAW_PREFIX` | `raw/` | Raw S3 prefix |
| `TRANSFORMED_PREFIX` | `transformed/` | Transformed S3 prefix |

---

# 💻 Run Locally

Configure AWS:

```bash
aws configure
```

Set environment variables:

```bash
export SECRET_NAME="Yahoo_Finance_Api"
export S3_BUCKET="finace-stock-data-dea"
export STOCK_SYMBOLS="AAPL,MSFT,GOOGL"
export RAW_BUCKET="finace-stock-data-dea"
export TRANSFORMED_BUCKET="finace-stock-data-dea"
export RAW_PREFIX="raw/"
export TRANSFORMED_PREFIX="transformed/"
```

Run ingestion:

```bash
python index.py
```

Then run transformation:

```bash
python transform.py
```

---

# 🐳 Run with Docker

Build the Docker image:

```bash
docker build -t stock-data-ingestion .
```

Run the container:

```bash
docker run --rm \
-e SECRET_NAME="Yahoo_Finance_Api" \
-e S3_BUCKET="finace-stock-data-dea" \
-e STOCK_SYMBOLS="AAPL,MSFT,GOOGL" \
-e RAW_BUCKET="finace-stock-data-dea" \
-e TRANSFORMED_BUCKET="finace-stock-data-dea" \
-e RAW_PREFIX="raw/" \
-e TRANSFORMED_PREFIX="transformed/" \
stock-data-ingestion
```

The container executes:

```text
index.py
    ↓
transform.py
```

---

# 🚀 Production Workflow

The production workflow is:

```text
                 Developer
                     │
                     ▼
                Python Code
                     │
                     ▼
                Dockerfile
                     │
                     ▼
                Docker Build
                     │
                     ▼
                Docker Image
                     │
                     ▼
                  AWS ECR
                     │
                     ▼
                AWS Batch
                     │
          ┌──────────┴──────────┐
          │                     │
          ▼                     ▼
 AWS Secrets Manager      Yahoo Finance API
          │                     │
          │ API Key             │ Stock Data
          └──────────┬──────────┘
                     │
                     ▼
                  index.py
                     │
                     ▼
                 S3 raw/
                     │
                     ▼
              transform.py
                     │
                     ▼
            S3 transformed/
                     │
                     ▼
             CloudWatch
                     │
                Job Failure
                     │
                     ▼
               EventBridge
                     │
                     ▼
                 SNS Topic
                     │
                     ▼
               Email Alert
```

---

# 🔁 Complete ETL Pipeline

The complete pipeline can be summarized as:

```text
                EXTRACT
                   │
                   ▼
         Yahoo Finance API
                   │
                   ▼
                index.py
                   │
                   ▼
              S3 raw/
                   │
                   │
                TRANSFORM
                   │
                   ▼
             transform.py
                   │
                   ▼
           Cleaned Stock Data
                   │
                   │
                  LOAD
                   │
                   ▼
          S3 transformed/
```

---

# 🧱 AWS Data Lake Structure

The S3 bucket follows a simple data lake structure:

```text
finace-stock-data-dea/
│
├── raw/
│   ├── stock_data_2026-08-08_10-00-00.json
│   ├── stock_data_2026-08-08_11-00-00.json
│   └── ...
│
└── transformed/
    ├── transformed_stock_data_2026-08-08_10-00-00.json
    ├── transformed_stock_data_2026-08-08_11-00-00.json
    └── ...
```

The `raw/` layer stores the original source data.

The `transformed/` layer stores cleaned and structured data.

---

# 📈 Example Output

A transformed record looks like:

```json
{
  "company_id": "AAPL",
  "company_name": "Apple Inc.",
  "currency": "USD",
  "current_price": 200.50,
  "day_low": 198.20,
  "day_high": 202.10
}
```

Multiple stocks are stored as a JSON array:

```json
[
  {
    "company_id": "AAPL",
    "company_name": "Apple Inc.",
    "currency": "USD",
    "current_price": 200.50,
    "day_low": 198.20,
    "day_high": 202.10
  },
  {
    "company_id": "MSFT",
    "company_name": "Microsoft Corporation",
    "currency": "USD",
    "current_price": 500.20,
    "day_low": 495.10,
    "day_high": 503.80
  }
]
```

---

# 🔒 Security Considerations

This project follows basic cloud security practices:

- API credentials are stored in AWS Secrets Manager.
- API keys are not hardcoded in Python.
- IAM permissions should follow least privilege.
- S3 access should be restricted to required buckets/prefixes.
- ECR access should be restricted to required repositories.
- AWS credentials should not be committed to GitHub.
- `.env` files containing credentials should not be committed.

Example `.gitignore`:

```text
.env
*.pem
credentials
__pycache__/
.venv/
venv/
```

---

# 🧪 Error Handling

The ingestion script handles API failures and retries requests when appropriate.

The transformation script raises errors when required S3 data cannot be found.

The Docker container executes the scripts sequentially:

```bash
python index.py && python transform.py
```

Therefore, if `index.py` fails, `transform.py` will not execute.

AWS Batch can detect the failed container/job and trigger the failure notification workflow.

---

# 📊 Monitoring

The pipeline can be monitored using AWS CloudWatch.

Important metrics/logs include:

- AWS Batch job status
- Container logs
- Job failures
- Job retries
- Execution duration
- Memory usage
- CPU usage

Example:

```text
AWS Batch
    │
    ▼
CloudWatch Logs
    │
    ▼
Monitor Job
    │
    ▼
Failure
    │
    ▼
EventBridge
    │
    ▼
SNS
    │
    ▼
Email
```

---

# 🔮 Future Improvements

The project can be extended with additional AWS and Data Engineering technologies.

## Data Processing

- Apache Spark
- PySpark
- AWS Glue
- AWS Glue Data Catalog
- Apache Airflow

## Storage

- Convert JSON to Parquet
- Partition S3 data by date
- Implement Bronze → Silver → Gold architecture

Example:

```text
S3
│
├── Bronze
│
├── Silver
│
└── Gold
```

## Analytics

- Amazon Athena
- Amazon Redshift
- Power BI
- Amazon QuickSight

## Orchestration

- Amazon EventBridge Scheduler
- Apache Airflow
- AWS Step Functions

## DevOps

- GitHub Actions
- CI/CD
- Infrastructure as Code
- Terraform
- AWS CloudFormation

## Data Quality

Add checks for:

- Null values
- Duplicate records
- Invalid stock symbols
- Invalid prices
- Missing API fields
- Unexpected schema changes

---

# 🎯 Skills Demonstrated

This project demonstrates practical experience with:

```text
Python
│
├── REST API
├── JSON
└── ETL
     │
     ▼
Amazon S3
     │
     ▼
AWS Secrets Manager
     │
     ▼
Docker
     │
     ▼
Amazon ECR
     │
     ▼
AWS Batch
     │
     ▼
IAM
     │
     ▼
CloudWatch / EventBridge
     │
     ▼
Amazon SNS
```

### Core Data Engineering Concepts

- ETL pipeline development
- API ingestion
- Data transformation
- Cloud storage
- Data lake concepts
- Containerization
- Batch processing
- IAM and security
- Secrets management
- Monitoring
- Failure notification
- AWS service integration

---

# 📌 Project Summary

This project implements a complete cloud-based stock data pipeline:

```text
Yahoo Finance API
        ↓
AWS Secrets Manager
        ↓
Docker
        ↓
Amazon ECR
        ↓
AWS Batch
        ↓
Python Ingestion
        ↓
Amazon S3 Raw
        ↓
Python Transformation
        ↓
Amazon S3 Transformed
        ↓
CloudWatch / EventBridge
        ↓
Amazon SNS
        ↓
Email Notification
```

The project demonstrates how multiple AWS services can be integrated to build a reliable, secure, and containerized **Data Engineering pipeline**.

---

# 📄 License

This project is created for educational and portfolio purposes.

Use the Yahoo Finance API according to its applicable terms and usage limits.
