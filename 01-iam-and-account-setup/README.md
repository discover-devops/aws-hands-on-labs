# 01 - AWS Account Setup and IAM Basics: Root User, MFA, Budgets, Users, Groups, Roles and Policies

[Back to home](../README.md)

Before we build anything on AWS, we make the account **safe** and **cost-controlled**. This module explains who can log in to your account, what they are allowed to do, and how you avoid a surprise bill.

**IAM (Identity and Access Management)** is the AWS service that controls **who** can do **what** on **which** resources. IAM is a **global** service (not tied to one Region), and there is no charge for using it.

---

## Topics in this module

| # | Topic | What you will understand |
|---|---|---|
| 1 | [AWS account and Free Tier](01-aws-account-and-free-tier.md) | How to create an account, and what the Free plan and Paid plan mean |
| 2 | [Root user and MFA](02-root-user-and-mfa.md) | Why the root user is dangerous, and how to lock it down |
| 3 | [Billing alerts and budgets](03-billing-alerts-and-budgets.md) | How to get an email before you spend money |
| 4 | [IAM users, groups and policies](04-iam-users-groups-policies.md) | The building blocks of IAM, and how to read a policy |
| 5 | [IAM roles](05-iam-roles.md) | Temporary access for services, apps and other accounts |
| 6 | [Policy evaluation logic](06-policy-evaluation-logic.md) | How AWS decides "allow" or "deny" |
| 7 | [IAM Identity Center vs IAM users](07-identity-center-vs-iam-users.md) | What real companies use for human access |
| 8 | [AWS CLI access](08-aws-cli-access.md) | `aws login`, `aws sso login` and access keys, and keeping keys off GitHub |
| - | [Lab: Secure a new AWS account](lab/README.md) | Do all of this yourself in the console |
| - | [Interview questions](interview-questions.md) | Test yourself |

---

## The big picture

![Root vs IAM users](diagrams/01-root-vs-iam-users.drawio.svg)

1. The **root user** creates the account. We protect it with **MFA** and then stop using it for daily work.
2. We set up **budgets** so we get an email before spending money.
3. We create an **admin group** and an **IAM user** for ourselves, and use that every day.
4. Apps and AWS services get access through **IAM roles**, never through saved passwords or keys.
5. The CLI gets **temporary credentials** with `aws login`.

---

## What comes next

After this module, go to [02 - Networking](../02-networking/README.md).

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
