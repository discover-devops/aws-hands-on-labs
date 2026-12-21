# 3. Billing Alerts and AWS Budgets: Avoid Surprise Bills

[Back to IAM module](README.md) | [Previous: Root user and MFA](02-root-user-and-mfa.md) | [Next: IAM users, groups and policies](04-iam-users-groups-policies.md)

---

## Context

The cloud is pay-as-you-go. That is great, until you forget to delete something. The **first thing** to do in a new account is to set up an **alert that emails you before you spend money**.

---

## AWS Budgets

**AWS Budgets** watches your cost or usage and sends you an email (or an SNS notification) when you cross a limit you set.

### Budget templates (the easy way)

In **Billing and Cost Management -> Budgets -> Create budget -> Use a template (simplified)**, you get ready-made templates:

| Template | What it does | Use it when |
|---|---|---|
| **Zero spend budget** | Emails you as soon as your spending goes above the Free Tier (one cent over) | Learning accounts. **Create this first.** |
| **Monthly cost budget** | Emails you when actual or forecasted monthly spend crosses your amount, for example USD 10 | Personal projects with a small allowed spend |

### Actual vs forecasted alerts

- **Actual:** you have **already** spent more than X.
- **Forecasted:** at the current rate, you **will** spend more than X by the end of the month. This gives you an early warning.

**Good practice:** set alerts at **80 percent actual** and **100 percent forecasted**.

> **Note about credits:** AWS Budgets can count your Free Tier credits as negative cost. Your budget may then stay quiet while your credits are being used up. In the budget's advanced options, check how credits are treated, and also keep an eye on the **Credits** page in the Billing console.

AWS Budgets itself is free for the first few budgets, which is more than enough for a learning account.

---

## Other cost tools (know the names)

| Tool | What it does |
|---|---|
| **Billing dashboard** | Shows your month-to-date spend and top services |
| **Free Tier page** | Shows your Free plan expiry date and credit balance |
| **Cost Explorer** | Charts of your spend by service, by day, by tag |
| **CloudWatch billing alarm** | An older way to alert on total charges. Billing metrics live only in the **us-east-1 (N. Virginia)** Region. |
| **Cost Anomaly Detection** | Uses machine learning to spot unusual spending |

---

## Habits that save money

1. **Do the cleanup** at the end of every lab.
2. Before you log off, check **EC2 -> Instances**, **Load Balancers**, **NAT Gateways**, **Elastic IPs** and **EBS Volumes**, in **every Region you used**.
3. Use the **smallest instance type** that works (`t3.micro` or `t2.micro` for labs).
4. Remember that **some resources cost money even when idle**: NAT Gateways, load balancers, unattached Elastic IPs, EBS volumes and snapshots.

---

[Previous: Root user and MFA](02-root-user-and-mfa.md) | [Next: IAM users, groups and policies](04-iam-users-groups-policies.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
