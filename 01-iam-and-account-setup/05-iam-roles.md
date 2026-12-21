# 5. IAM Roles: Temporary Access Without Passwords

[Back to IAM module](README.md) | [Previous: Users, groups, policies](04-iam-users-groups-policies.md) | [Next: Policy evaluation](06-policy-evaluation-logic.md)

---

## Context

The MyBank app runs on an EC2 instance. It needs to read customer statements from an S3 bucket. How does the app prove to S3 that it's allowed?

**Bad answer:** create an IAM user, generate access keys, and paste them into the app's config file.

- If the server is hacked, the keys are stolen.
- If the code goes to GitHub, the keys are public.
- The keys never expire, unless someone remembers to rotate them.

**Good answer:** give the EC2 instance an **IAM role**.

---

## What is an IAM role?

> **An IAM role is an identity with permissions, but with NO password and NO long-term keys. Someone (or something) "assumes" it, and gets temporary credentials that expire automatically.**

A role has two parts:

| Part | Question it answers | Example |
|---|---|---|
| **Trust policy** | **Who** is allowed to assume this role? | "The EC2 service" |
| **Permissions policy** | **What** can the role do? | "Read objects in bucket mybank-docs" |

---

## How it works

![IAM role flow](diagrams/04-iam-role-flow.drawio.svg)

1. The EC2 instance has the role attached (through an **instance profile**).
2. AWS **STS** (Security Token Service) issues **temporary credentials** for the role.
3. The credentials are delivered to the instance through the instance metadata service, and the AWS SDK and CLI pick them up **automatically**. They are **rotated automatically** before they expire.
4. The app calls S3 with these temporary credentials. **No keys are stored anywhere.**

---

## Common uses of roles

| Who assumes the role | Example |
|---|---|
| **An AWS service** | An EC2 instance reads from S3, a Lambda function writes to DynamoDB |
| **A user in another AWS account** | An auditor from the security account gets read-only access to the prod account (cross-account access) |
| **A federated user** | An employee who logs in with the company's Microsoft Entra ID or Okta account |
| **A CI/CD pipeline** | GitHub Actions deploys to AWS using OIDC, with no stored keys |
| **An IAM user switching roles** | An admin normally works with read-only access, and **switches role** to admin only when needed |

---

## Users vs roles

| | **IAM user** | **IAM role** |
|---|---|---|
| Credentials | Long-term password and/or access keys | **Temporary** credentials only |
| Used by | One specific person | Anyone (or anything) the trust policy allows |
| Expires? | No, until you delete or rotate it | Yes, automatically (minutes to hours) |
| Best for | Small setups, break-glass access | Services, apps, cross-account access, federated humans |

**Rule of thumb:** if it's not a human sitting at a keyboard, it should be a **role**.

---

## Service-linked roles (just know the term)

Some AWS services create a special role for themselves, for example `AWSServiceRoleForElasticLoadBalancing`. These are **service-linked roles**. AWS manages them, and you usually don't touch them.

---

[Previous: Users, groups, policies](04-iam-users-groups-policies.md) | [Next: Policy evaluation](06-policy-evaluation-logic.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
