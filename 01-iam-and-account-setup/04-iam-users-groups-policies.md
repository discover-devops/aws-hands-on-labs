# 4. IAM Users, Groups and Policies

[Back to IAM module](README.md) | [Previous: Billing alerts](03-billing-alerts-and-budgets.md) | [Next: IAM roles](05-iam-roles.md)

---

## Context

A small team of 5 people shares one AWS account. If everyone logs in as root:

- You can't tell **who** deleted the production database.
- Everyone can do **everything**, including closing the account.
- When someone leaves the company, you must change the password for everyone.

IAM fixes this: **one identity per person, and only the permissions that person needs.**

---

## The building blocks

![IAM building blocks](diagrams/02-iam-building-blocks.drawio.svg)

| Block | Simple meaning | Example |
|---|---|---|
| **IAM user** | One identity for one person (or, in older setups, one app). Has a password for the console and/or access keys for the CLI. | `priya` |
| **IAM group** | A collection of users. Attach permissions once, and every member gets them. | `Developers` |
| **IAM role** | An identity that is **assumed** temporarily, with no password. Used by AWS services, apps and other accounts. | `ec2-s3-read-role` |
| **Policy** | A JSON document that says what is allowed or denied | `AmazonS3ReadOnlyAccess` |

**Rules to remember**

- A user can be in **many groups**. Groups **cannot** contain other groups.
- A new IAM user has **no permissions** at all until you give them some.
- **Best practice:** attach policies to **groups**, not directly to users. Moving a person from "Developers" to "Admins" is then one click.

---

## Least privilege

> **Give every identity only the permissions it needs to do its job, and nothing more.**

**Real-world example:** In a food-delivery company, the data analytics team needs to **read** order data in S3. They do not need to **delete** it, and they don't need access to the payment database. So they get read-only access to one bucket, not `AdministratorAccess`.

---

## Types of policies

| Type | Who writes it | Notes |
|---|---|---|
| **AWS managed policy** | AWS | Ready-made, for example `AdministratorAccess`, `ReadOnlyAccess`, `AmazonS3ReadOnlyAccess`. AWS updates them. Easy, but often too broad. |
| **Customer managed policy** | You | Reusable, version-controlled, and exactly fits your needs. **Best for production.** |
| **Inline policy** | You | Embedded directly in one user, group or role. Deleted with it. Use rarely. |

Policies can also be:

- **Identity-based:** attached to a user, group or role ("what can this identity do?")
- **Resource-based:** attached to a resource, like an S3 bucket policy ("who can access this bucket?")

---

## Anatomy of a policy

![Policy anatomy](diagrams/03-policy-json-anatomy.drawio.svg)

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject"],
      "Resource": "arn:aws:s3:::mybank-docs/*",
      "Condition": {
        "IpAddress": { "aws:SourceIp": "203.0.113.0/24" }
      }
    }
  ]
}
```

| Field | Meaning |
|---|---|
| `Version` | The policy language version. Always use `2012-10-17`. |
| `Statement` | A list of rules |
| `Effect` | `Allow` or `Deny` |
| `Action` | Which API actions, in the format `service:Action`, for example `s3:GetObject` or `ec2:StartInstances`. `*` is a wildcard. |
| `Resource` | Which resource, as an **ARN** (Amazon Resource Name) |
| `Condition` | Optional. Extra rules, for example only from an IP range, only with MFA, or only in one Region. |

**Read it aloud:** "**Allow** reading files from the bucket **mybank-docs**, but **only** from the office IP range."

### What is an ARN?

An **Amazon Resource Name** uniquely identifies any AWS resource:

```
arn:aws:s3:::mybank-docs/statement.pdf
arn:aws:ec2:ap-south-1:123456789012:instance/i-0abc123def456
arn:aws:iam::123456789012:user/priya
```

Format: `arn:partition:service:region:account-id:resource`

---

## Password policy and user hygiene

- Set an **account password policy**: minimum length, complexity, and rotation if your company needs it.
- Turn on **MFA for every human user**.
- Use the **IAM credential report** and **last accessed** information to find unused users and permissions, and remove them.
- When someone leaves the team, **disable or delete their user immediately**.

---

[Previous: Billing alerts](03-billing-alerts-and-budgets.md) | [Next: IAM roles](05-iam-roles.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
