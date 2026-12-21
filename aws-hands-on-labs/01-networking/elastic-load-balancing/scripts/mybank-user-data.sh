#!/bin/bash
# =====================================================================
#  MyBank demo web server - EC2 User Data script
#  OS: Amazon Linux 2023
#
#  HOW TO USE:
#   - Launch the FIRST instance with:   SERVER_NAME="Server A"
#   - Launch the SECOND instance with:  SERVER_NAME="Server B"
#  Only change the one line below. Nothing else.
# =====================================================================

SERVER_NAME="Server A"

# ---------------------------------------------------------------------
# Pick a banner colour, so students can see the change at one glance
#   Server A = blue, Server B = green, anything else = orange
# ---------------------------------------------------------------------
case "$SERVER_NAME" in
  "Server A") COLOR="#1565C0" ;;
  "Server B") COLOR="#2E7D32" ;;
  *)          COLOR="#EF6C00" ;;
esac

# 1. Install the Apache web server
dnf install -y httpd

# 2. Read instance details from the Instance Metadata Service (IMDSv2)
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
md() {
  curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
    "http://169.254.169.254/latest/meta-data/$1"
}
INSTANCE_ID=$(md instance-id)
AZ=$(md placement/availability-zone)
PRIVATE_IP=$(md local-ipv4)

# 3. Home page  ->  http://<load-balancer-dns>/
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>MyBank - $SERVER_NAME</title>
  <style>
    body   { font-family: Arial, sans-serif; margin: 0; background: #f4f6f8; }
    header { background: #0d1b2a; color: #fff; padding: 18px 32px; font-size: 26px; }
    .served{ background: $COLOR; color: #fff; padding: 28px 32px; }
    .served h2 { margin: 0; font-size: 40px; }
    .box   { background: #fff; margin: 24px 32px; padding: 20px 28px;
             border-radius: 10px; box-shadow: 0 1px 4px rgba(0,0,0,.15); }
    td     { padding: 6px 18px 6px 0; font-size: 18px; }
    .money { font-size: 30px; font-weight: bold; color: #0d1b2a; }
  </style>
</head>
<body>
  <header>&#127974; MyBank &nbsp;|&nbsp; Net Banking</header>

  <div class="served">
    <h2 id="served-by">Served by: $SERVER_NAME</h2>
    <p>Refresh the page. If the load balancer is working, the server name will change.</p>
  </div>

  <div class="box">
    <h3>Which server answered you?</h3>
    <table>
      <tr><td><b>Server name</b></td><td>$SERVER_NAME</td></tr>
      <tr><td><b>Instance ID</b></td><td>$INSTANCE_ID</td></tr>
      <tr><td><b>Availability Zone</b></td><td>$AZ</td></tr>
      <tr><td><b>Private IP</b></td><td>$PRIVATE_IP</td></tr>
    </table>
  </div>

  <div class="box">
    <h3>Savings Account XXXX-4521</h3>
    <p class="money">&#8377; 1,25,430.50</p>
    <p>Demo data only. This is a training app, not a real bank.</p>
    <p><a href="/loans/">Go to Loans &rarr;</a></p>
  </div>
</body>
</html>
EOF

# 4. Loans page  ->  http://<load-balancer-dns>/loans/
#    (used later for ALB path-based routing)
mkdir -p /var/www/html/loans
cat > /var/www/html/loans/index.html <<EOF
<!DOCTYPE html>
<html>
<head><meta charset="utf-8"><title>MyBank Loans - $SERVER_NAME</title></head>
<body style="font-family: Arial, sans-serif; margin: 0;">
  <div style="background: $COLOR; color: #fff; padding: 28px 32px;">
    <h2 id="served-by" style="margin:0; font-size:40px;">Loans page - Served by: $SERVER_NAME</h2>
  </div>
  <div style="padding: 24px 32px; font-size: 18px;">
    <p>Home loan from 8.5% p.a. &nbsp;|&nbsp; Car loan from 9.1% p.a. (demo data)</p>
    <p>Instance: $INSTANCE_ID &nbsp;|&nbsp; AZ: $AZ</p>
    <p><a href="/">&larr; Back to Home</a></p>
  </div>
</body>
</html>
EOF

# 5. Health check page  ->  http://<load-balancer-dns>/health.html
#    The load balancer calls this page again and again.
#    200 OK  = healthy.  404 / no answer = unhealthy.
echo "OK" > /var/www/html/health.html

# 6. Start Apache now, and also after every reboot
systemctl enable --now httpd
