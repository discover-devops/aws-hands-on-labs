# AWS IAM and Account Security: Interview Questions

[Back to IAM module](README.md)

Try to answer by yourself first. Then read the short answer.

---

## Root user and account

**1. What is the AWS root user? Why shouldn't you use it every day?**
It is the identity created at sign-up, with full, unrestricted access that IAM policies can't limit. If it's compromised, the attacker controls everything. Use it only for the few tasks that need it.

**2. Name three tasks that only the root user can do.**
Change the account email or root password, close the account, change the Support plan. Also restoring access when all IAM admins are locked out.

**3. What are the first things you do in a new AWS account?**
MFA on root, no root access keys, a budget alert, an admin identity (Identity Center or an IAM user with MFA), and then stop using root.

**4. What is MFA? Which types does AWS support?**
A second factor beyond the password. AWS supports passkeys and FIDO2 security keys, virtual authenticator apps, and hardware TOTP tokens. You can register up to 8 devices per root or IAM user.

**5. How do you avoid surprise AWS bills?**
AWS Budgets (zero spend and monthly cost budgets, with actual and forecasted alerts), cleanup after labs, checking every Region used, and remembering that idle resources like NAT Gateways and load balancers still cost money.

---

## IAM basics

**6. What is the difference between an IAM user, group and role?**
User: a long-term identity for one person. Group: a collection of users that share permissions. Role: an identity with no long-term credentials that is assumed temporarily by services, apps, other accounts or federated users.

**7. Can a group contain another group?**
No. Groups contain only users.

**8. What permissions does a new IAM user have?**
None. Everything is denied until a policy allows it.

**9. What is the principle of least privilege?**
Give each identity only the permissions it needs for its job, and nothing more.

**10. What are the main parts of an IAM policy statement?**
Effect (Allow or Deny), Action (API actions such as `s3:GetObject`), Resource (ARN), and an optional Condition.

**11. AWS managed vs customer managed vs inline policies?**
AWS managed: written and updated by AWS, often broad. Customer managed: written by you, reusable, best for least privilege. Inline: embedded in a single identity and deleted with it.

**12. Identity-based vs resource-based policy?**
Identity-based is attached to a user, group or role (what can this identity do). Resource-based is attached to a resource such as an S3 bucket (who can access this resource).

**13. Is IAM global or Regional?**
Global.

---

## Roles and evaluation

**14. How should an app on EC2 access S3?**
Attach an IAM role to the instance (instance profile). The SDK automatically gets temporary, auto-rotated credentials from STS. Never store access keys on the instance.

**15. What are the two policies on a role?**
The trust policy (who can assume the role) and the permissions policy (what the role can do).

**16. What does AWS STS do?**
The Security Token Service issues temporary security credentials, for example when a role is assumed.

**17. Explain the IAM policy evaluation logic.**
By default everything is denied (implicit deny). An explicit allow overrides that. An explicit deny in any policy always overrides any allow.

**18. A user is in two groups. One allows `s3:*`, the other denies `s3:DeleteBucket`. Can they delete a bucket?**
No. The explicit deny wins.

**19. How do identity-based and resource-based policies combine in the same account?**
As a union: the action is allowed if either one allows it, unless there is an explicit deny.

**20. What is a permissions boundary?**
A managed policy that sets the maximum permissions an identity-based policy can grant to a user or role. The effective permissions are the intersection of the two.

---

## Access in real companies

**21. Why do companies use IAM Identity Center instead of IAM users?**
Single sign-on with the company directory, central access to many AWS accounts through permission sets, temporary credentials, and one place to remove access when someone leaves.

**22. What is the recommended way to give the AWS CLI credentials on a laptop?**
Temporary credentials: `aws login` (console credentials) or `aws sso login` (Identity Center). Avoid long-term access keys.

**23. Your access keys were pushed to a public GitHub repo. What do you do?**
Deactivate and delete the key immediately, check CloudTrail and billing in all Regions for unknown resources and remove them, contact AWS Support, and clean the key from the Git history.

**24. How many access keys can an IAM user have? Why does that matter?**
Two. You can create the new key, update your apps, and then delete the old key, which lets you rotate keys without downtime.

**25. How does GitHub Actions deploy to AWS without stored keys?**
It uses OIDC federation to assume an IAM role and get temporary credentials.

---

### Keep Learning with Rahul Chaubey

| Channel | Link |
|---|---|
| YouTube | [Build Automate Architect](https://www.youtube.com/@BuildAutomateArchitect) |
| Website | [rahulchaubeyconsulting.com](https://rahulchaubeyconsulting.com/) |
| Telegram | [t.me/BuildAutomateArchitect](https://t.me/BuildAutomateArchitect) |
| LinkedIn | [linkedin.com/in/chaubeyrahul](https://www.linkedin.com/in/chaubeyrahul/) |

If this repo helped you, give it a star. It helps other learners find it.
