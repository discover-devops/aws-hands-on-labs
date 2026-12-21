# 2. The Root User and Multi-Factor Authentication (MFA)

[Back to IAM module](README.md) | [Previous: AWS account](01-aws-account-and-free-tier.md) | [Next: Billing alerts and budgets](03-billing-alerts-and-budgets.md)

---

## What is the root user?

The **root user** is the identity that is created when you sign up. It logs in with the **email address and password** you used at sign-up.

> **The root user has full, unlimited access to everything in the account, and you cannot restrict it with IAM policies.**

If someone steals the root password, they own your account: they can delete everything, run up a huge bill, or even close the account.

![Root vs IAM users](diagrams/01-root-vs-iam-users.drawio.svg)

---

## Golden rules for the root user

1. **Turn on MFA** for the root user. AWS now **requires** this for every account type.
2. **Don't create access keys** for the root user. If they exist, delete them.
3. **Create an admin IAM user (or Identity Center user) for daily work**, and log in with that.
4. **Use root only for the few tasks that need it.**
5. Use a **strong, unique password**, and keep the root email account itself secure (with MFA on the email too).

### Tasks that need the root user (examples)

| Task | Why only root |
|---|---|
| Change the account email, account name or root password | It's the owner's identity |
| Close the AWS account | Only the owner can do it |
| Change your AWS Support plan | Account-level billing decision |
| Restore access when all IAM admins are locked out | Root can't be locked out by IAM |
| Turn on MFA Delete for an S3 bucket | Special protection setting |

For daily work, **none** of these come up. So the root user stays locked away.

---

## What is MFA?

**Multi-Factor Authentication** means you need **two things** to log in:

1. **Something you know**: your password
2. **Something you have**: your phone or a security key

Even if a hacker steals your password, they can't log in without your phone or key.

### MFA types supported by AWS

| Type | Example | Notes |
|---|---|---|
| **Passkey or security key (FIDO2)** | YubiKey, your phone or laptop passkey | Strongest, and phishing-resistant |
| **Virtual authenticator app** | Google Authenticator, Microsoft Authenticator, Authy | Most common for students |
| **Hardware TOTP token** | A small device that shows a 6-digit code | Used in some companies |

**Good to know**

- You can register **up to 8 MFA devices** for the root user and for each IAM user. Register at least **two** (for example your phone and a backup), so you aren't locked out if you lose one.
- Root user MFA is **enforced** for all AWS account types. If MFA is not set up yet, AWS asks you to register it within 35 days of your first console sign-in attempt.
- MFA on the root user protects **only the root user**. Each IAM user needs its own MFA.

---

## Real-world example

A common story: a developer's laptop gets malware that steals saved browser passwords, including the AWS root password. Without MFA, the attacker logs in and starts dozens of expensive GPU instances for crypto mining. The company sees a huge bill days later. **With MFA, the stolen password alone is useless.**

---

[Previous: AWS account](01-aws-account-and-free-tier.md) | [Next: Billing alerts and budgets](03-billing-alerts-and-budgets.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
