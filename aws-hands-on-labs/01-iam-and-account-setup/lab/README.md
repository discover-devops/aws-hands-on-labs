# Lab: Secure a New AWS Account Step by Step (Root MFA, Budget, Admin User, Least Privilege, CLI)

[Back to IAM module](../README.md)

## Goal

Take a brand-new AWS account and make it safe for learning:

1. Root user protected with **MFA**
2. A **zero spend budget** that emails you before you pay anything
3. An **admin group** and your own **admin IAM user** with MFA, for daily work
4. A friendly **sign-in URL** (account alias)
5. A **read-only user** to prove least privilege and implicit deny
6. The **AWS CLI** working with `aws login`, with no access keys

![Root vs IAM users](../diagrams/01-root-vs-iam-users.drawio.svg)

## Lab facts

| Item | Value |
|---|---|
| Time | About 40 minutes |
| Cost | Free. IAM and the first budgets don't cost anything. |
| You need | A new AWS account, a phone with an authenticator app (Google Authenticator, Microsoft Authenticator or Authy), and AWS CLI v2 on your laptop for Part 7 |

---

## Part 1 - Protect the root user with MFA

1. Sign in at [console.aws.amazon.com](https://console.aws.amazon.com) as **Root user** (email and password).
2. Click your **account name** (top right) and choose **Security credentials**.
3. Under **Multi-factor authentication (MFA)**, click **Assign MFA device**.
4. **Device name:** `root-phone`
5. **MFA device type:** **Authenticator app** (or **Passkey or security key** if you have one). Click **Next**.
6. Open your authenticator app and scan the **QR code**.
7. Enter **two codes in a row** from the app (MFA code 1, wait for it to change, then MFA code 2).
8. Click **Add MFA**.

**Check:** the MFA section now shows your device.

> **Tip:** add a **second MFA device** (for example a second phone or a security key) the same way, so you are never locked out. You can register up to 8.

On the same page, check **Access keys**. There should be **none** for the root user. If any exist, delete them.

---

## Part 2 - Let IAM users see billing

By default, even an IAM admin **cannot** see the Billing pages. Only root can turn this on.

1. Still as root, click your **account name** and choose **Account**.
2. Scroll to **IAM user and role access to Billing information** and click **Edit**.
3. Tick **Activate IAM Access** and click **Update**.

---

## Part 3 - Create a zero spend budget

1. Search for **Billing and Cost Management** and open it.
2. In the left menu, click **Budgets**, then **Create budget**.
3. **Budget setup:** **Use a template (simplified)**
4. **Templates:** **Zero spend budget**
5. **Budget name:** `zero-spend-alert`
6. **Email recipients:** your email address
7. Click **Create budget**.

**Optional:** create a second budget with the **Monthly cost budget** template, amount `10` (USD), to get a forecast warning too.

**Check:** the budget appears in the list. You will get an email if you spend even one cent beyond the Free Tier.

---

## Part 4 - Create the Admins group and your admin user

### 4.1 Create the group

1. Search for **IAM** and open it.
2. Left menu: **User groups** -> **Create group**.
3. **User group name:** `Admins`
4. **Attach permissions policies:** search for and tick **AdministratorAccess**.
5. Click **Create user group**.

### 4.2 Create your user

1. Left menu: **Users** -> **Create user**.
2. **User name:** `yourname-admin` (for example `rahul-admin`)
3. Tick **Provide user access to the AWS Management Console**.
4. If you are asked what type of user to create, choose **I want to create an IAM user**. (Identity Center is the recommended choice in companies; see [topic 7](../07-identity-center-vs-iam-users.md) for why we don't use it on a Free plan account.)
5. **Console password:** **Custom password**. Type a strong password.
6. Untick **Users must create a new password at next sign-in** (you are creating it for yourself).
7. Click **Next**.
8. **Permissions options:** **Add user to group**, then tick **Admins**. Click **Next**.
9. Review, then click **Create user**.
10. On the success page, copy the **Console sign-in URL**. It looks like `https://123456789012.signin.aws.amazon.com/console`.

### 4.3 Set an account alias (friendly sign-in URL)

1. Go to the **IAM Dashboard**.
2. On the right, under **AWS Account**, find **Account Alias** and click **Create**.
3. Type a unique alias, for example `rahul-aws-learning`, and click **Save changes**.

Your sign-in URL is now `https://rahul-aws-learning.signin.aws.amazon.com/console`.

### 4.4 Sign in as your admin user and add MFA

1. **Sign out** of the root user.
2. Open the new sign-in URL, and log in as `yourname-admin`.
3. Click your user name (top right) and choose **Security credentials**.
4. Under **Multi-factor authentication (MFA)**, click **Assign MFA device** and repeat the steps from Part 1, with device name `admin-phone`.
5. Sign out and sign in again. You are now asked for the MFA code.

**From now on, use this admin user for all labs. Don't use root.**

---

## Part 5 - Prove least privilege with a read-only user

### 5.1 Create the group and user

1. **IAM -> User groups -> Create group**, name `ReadOnly`, attach **ReadOnlyAccess**, then **Create user group**.
2. **IAM -> Users -> Create user**, name `student-readonly`, with console access, an IAM user, and a custom password. Add it to group **ReadOnly**, then **Create user**.

### 5.2 Test it

1. Open a **private / incognito** browser window, so you stay logged in as admin in the normal window.
2. Go to your sign-in URL and log in as `student-readonly`.
3. Go to **EC2 -> Instances**. You **can** see the page (read is allowed).
4. Go to **S3 -> Create bucket**, enter any unique name, and click **Create bucket**.

**Expected result:** an error saying that you don't have permission (an `AccessDenied` error for `s3:CreateBucket`).

**Why?** `ReadOnlyAccess` allows only read actions. Nothing allows `s3:CreateBucket`, so the **implicit deny** applies. See [policy evaluation](../06-policy-evaluation-logic.md).

### 5.3 See an explicit deny beat an allow

1. Back in the **admin** window, go to **IAM -> User groups -> ReadOnly -> Permissions -> Add permissions -> Create inline policy**.
2. Choose the **JSON** editor and paste:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Deny",
      "Action": "ec2:DescribeInstances",
      "Resource": "*"
    }
  ]
}
```

3. Click **Next**, name it `deny-ec2-describe`, and click **Create policy**.
4. In the **incognito** window, refresh **EC2 -> Instances**.

**Expected result:** the instances list now shows an authorization error, even though `ReadOnlyAccess` allows `ec2:DescribeInstances`. **The explicit deny wins.**

---

## Part 6 - Check the IAM security recommendations

1. Go to the **IAM Dashboard**.
2. Look at **Security recommendations**. You should see green checks for root MFA and for no root access keys.

---

## Part 7 - Use the AWS CLI with aws login (no access keys)

On your laptop (AWS CLI v2 installed):

```bash
aws --version
```

If `aws login` is not recognised in the next step, update the AWS CLI to the latest version.

```bash
aws login
```

1. If the CLI asks for a Region, type `ap-south-1`.
2. A browser opens. Sign in as **yourname-admin** with MFA, or pick your active console session.
3. Go back to the terminal.

Test it:

```bash
aws sts get-caller-identity
```

**Expected output** (your numbers will differ):

```json
{
    "UserId": "AIDAXXXXXXXXXXXXXXXXX",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/rahul-admin"
}
```

Your CLI is now working **without any access keys** saved on your laptop.

> **If you used `aws configure` with access keys before:** after `aws login` works, go to **IAM -> Users -> your user -> Security credentials** and **deactivate and delete** the old access key. Then remove the keys from `~/.aws/credentials`.

---

## Part 8 - Cleanup

Delete only the **test** items. **Keep** your admin user, MFA and budget: you will use them in every future lab.

1. **IAM -> Users** -> select `student-readonly` -> **Delete**.
2. **IAM -> User groups** -> select `ReadOnly` -> **Delete**.

---

## What you proved

- Root is protected with MFA and has no access keys.
- You get an email before any spending.
- You work every day as an **admin IAM user with MFA**, not as root.
- A new identity can do **nothing** until you allow it (implicit deny).
- An **explicit deny** beats an allow.
- The CLI works with **temporary credentials** from `aws login`.

Next: [Interview questions](../interview-questions.md) | [02 - Networking](../../02-networking/README.md)

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
