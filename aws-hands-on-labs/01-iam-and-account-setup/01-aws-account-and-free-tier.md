# 1. Creating an AWS Account and Understanding the Free Tier

[Back to IAM module](README.md) | [Next: Root user and MFA](02-root-user-and-mfa.md)

---

## What you need to sign up

- An **email address** that has never been used for an AWS account. This becomes the **root user** login.
- A **phone number** for verification.
- A **payment method** (credit or debit card). It is required even for the Free plan.

Sign up at [aws.amazon.com](https://aws.amazon.com) and choose **Create an AWS account**.

> **Tip for students:** use a separate email for AWS (for example `yourname.aws@gmail.com`), so billing and security emails don't get lost in your personal inbox.

---

## The AWS Free Tier (for accounts created after 15 July 2025)

AWS changed the Free Tier in July 2025. The old "12 months free" model is gone for new accounts. Now it works with **credits** and a choice of **two plans**.

| | **Free plan** | **Paid plan** |
|---|---|---|
| Sign-up credits | USD 100 | USD 100 |
| Extra credits | Up to USD 100 more by completing activities (for example, setting up a budget or launching an EC2 instance) | Same |
| Will you be charged? | **No.** You are not charged until you upgrade to Paid. | Yes, when usage goes beyond your credits |
| How long | Up to **6 months**, or until the credits run out, whichever comes first | No end date |
| Services | A large set of services, but not all | All AWS services |
| Always-free offers | Yes | Yes |

**Important points**

- The Free plan and credits are only for **new** customers. If you had an AWS account before, you may not be eligible.
- When the Free plan ends, you must **upgrade to Paid** to keep using the account.
- **Watch out:** on a Free plan account, joining **AWS Organizations** (or setting up AWS Control Tower) upgrades the account to the **Paid plan**, and the Free Tier credits **expire immediately**. Don't enable Organizations on your learning account.
- Always check the current rules on the official [AWS Free Tier page](https://aws.amazon.com/free/). AWS changes them from time to time.

---

## Free does not mean "no risk"

Even with credits, it's easy to waste money by mistake:

- Forgetting to **delete** a lab (a NAT Gateway or a load balancer costs money every hour)
- Launching a **big instance type** by mistake
- Leaving **Elastic IPs** or **EBS volumes** behind after terminating an instance

That's why topic 3 (budgets) comes **before** we build anything.

---

## Account ID and sign-in URL

Every AWS account has a 12-digit **Account ID**, for example `123456789012`.

IAM users sign in at a special URL:

```
https://123456789012.signin.aws.amazon.com/console
```

You can replace the number with a friendly **account alias**, for example:

```
https://mybank-learning.signin.aws.amazon.com/console
```

We set this up in the lab.

---

[Next: Root user and MFA](02-root-user-and-mfa.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
