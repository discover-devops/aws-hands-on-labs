# 8. AWS CLI Access: aws login, aws sso login and Access Keys

[Back to IAM module](README.md) | [Previous: Identity Center](07-identity-center-vs-iam-users.md) | [Lab: Secure a new account](lab/README.md)

---

## Context

The console is great for learning. But engineers also use the **AWS CLI** (command line), scripts, Terraform and SDKs. These need **credentials** too. How you give those credentials makes a big security difference.

![CLI access options](diagrams/07-cli-access-options.drawio.svg)

---

## Option 1 (recommended): `aws login` with your console credentials

Since November 2025, the AWS CLI can use the **same login you use for the console**.

```bash
aws login
```

- A browser window opens, and you sign in (or pick an active console session).
- The CLI gets **temporary credentials** and refreshes them automatically.
- **No access keys** are created or stored on your laptop.
- It works for root, IAM users and IAM federation. (If you use Identity Center, use option 2.)
- To end the session: `aws logout`
- On a remote server with no browser: `aws login --remote`

You need a recent version of **AWS CLI v2**. Check with `aws --version`, and update it if `aws login` is not recognised.

---

## Option 2: `aws sso login` (IAM Identity Center users)

If your company uses Identity Center:

```bash
aws configure sso      # one-time setup: start URL, Region, account, role
aws sso login          # every day
```

You also get temporary credentials here, with no long-term keys.

---

## Option 3 (avoid if you can): long-term access keys with `aws configure`

```bash
aws configure
# AWS Access Key ID:     AKIA................
# AWS Secret Access Key: ....................
# Default region name:   ap-south-1
# Default output format: json
```

The keys are saved in plain text in `~/.aws/credentials`. They **never expire** on their own.

**If you must use access keys:**

- **Never** create access keys for the **root** user.
- **Never** put keys in code, in a Dockerfile, or in a Git repository.
- Add `.aws/` and any `.env` files to `.gitignore`.
- **Rotate** them regularly (an IAM user can have at most **2** access keys, so you can rotate without downtime).
- Delete keys you no longer use (check "Last used" in the IAM console).

---

## Real-world example: keys pushed to GitHub

This happens very often. A student pushes a Terraform project to a public GitHub repo, and the `terraform.tfvars` file contains AWS access keys.

- Bots scan GitHub for AWS keys **within minutes**.
- The attacker starts expensive instances in many Regions for crypto mining.
- AWS often detects the leak (it works with GitHub's secret scanning) and may attach a quarantine policy to the user, but **by then the bill may already be large**.

**What to do if your keys leak:**

1. **Deactivate and delete** the key in IAM immediately.
2. Check **CloudTrail** and the **Billing** page in **every Region** for resources you didn't create, and delete them.
3. Contact **AWS Support** and explain what happened.
4. Remove the key from the Git history too. Deleting the file in a new commit is **not** enough.

---

## Inside AWS: no keys at all

| Where your code runs | How it gets credentials |
|---|---|
| EC2 instance | **IAM role** (instance profile) |
| Lambda function | **Execution role** |
| ECS / EKS containers | **Task role** / **IAM roles for service accounts or Pod Identity** |
| AWS CloudShell | Uses your console login automatically |
| GitHub Actions | **OIDC role**, with no stored secrets |

---

[Previous: Identity Center](07-identity-center-vs-iam-users.md) | [Lab: Secure a new account](lab/README.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
