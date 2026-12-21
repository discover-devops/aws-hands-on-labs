# 7. IAM Identity Center vs IAM Users: What Real Companies Use

[Back to IAM module](README.md) | [Previous: Policy evaluation](06-policy-evaluation-logic.md) | [Next: AWS CLI access](08-aws-cli-access.md)

---

## Context

You now know IAM users. But a real company has:

- **Hundreds of employees**, who already have a company login (Microsoft Entra ID, Okta, Google Workspace)
- **Many AWS accounts**: dev, test, prod, security, shared services

Creating an IAM user for each person in each account would mean thousands of users and passwords. When someone leaves, you'd have to find and delete all of them.

The modern answer is **AWS IAM Identity Center** (formerly called AWS SSO).

---

## How Identity Center works

![Identity Center](diagrams/06-identity-center.drawio.svg)

1. Identity Center connects to the **company directory**, or stores users itself.
2. You create **permission sets**, for example `Admin`, `Developer`, `ReadOnly`. A permission set is a template of policies.
3. You assign **group + permission set + AWS account**. For example: "Developers get `Developer` in the dev account and `ReadOnly` in prod".
4. Users log in **once** at the AWS access portal (single sign-on) and pick the account and role they need.
5. Behind the scenes they get **temporary credentials** through a role. **No IAM user, no long-term password, no access keys.**

When an employee leaves, you disable them **once** in the company directory, and their access to every AWS account is gone.

---

## Which one should you use?

| Situation | Use |
|---|---|
| A company with many people and/or many AWS accounts | **IAM Identity Center** (AWS recommended) |
| Your personal learning account on the **Free plan** | An **IAM user** with MFA (see the note below) |
| Emergency "break-glass" access if SSO is down | A small number of IAM users with MFA, kept locked away |
| Apps and AWS services | **IAM roles** (never users) |

> **Note for Free plan accounts:** to use Identity Center for AWS account access, you enable **AWS Organizations**. On a **Free plan** account, enabling AWS Organizations upgrades the account to the **Paid plan**, and the Free Tier credits **expire immediately** (see [topic 1](01-aws-account-and-free-tier.md)). That's why our lab uses an IAM user with MFA. In your job, you will most likely use Identity Center.

---

## Real-world example

A large Indian IT services company manages 200+ AWS accounts for different clients and teams. Employees log in with their company email through Identity Center. A project manager gets `ReadOnly` on the client's prod account, and an engineer gets `Developer` on dev. When the engineer moves to another project, HR's change in the directory automatically removes the old access.

---

[Previous: Policy evaluation](06-policy-evaluation-logic.md) | [Next: AWS CLI access](08-aws-cli-access.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
