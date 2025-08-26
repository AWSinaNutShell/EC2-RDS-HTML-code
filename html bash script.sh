#!/bin/bash
set -euxo pipefail

# Detect package manager and install Apache
if command -v yum >/dev/null 2>&1; then
    yum update -y
    yum install -y httpd
    systemctl enable --now httpd
elif command -v dnf >/dev/null 2>&1; then
    dnf update -y
    dnf install -y httpd
    systemctl enable --now httpd
elif command -v apt-get >/dev/null 2>&1; then
    apt-get update -y
    apt-get install -y apache2
    systemctl enable --now apache2
fi

# Allow HTTP through firewall if running
if command -v firewall-cmd >/dev/null 2>&1; then
    firewall-cmd --permanent --add-service=http || true
    firewall-cmd --reload || true
fi

# Deploy HTML page
cat << 'EOF' > /var/www/html/index.html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Welcome to My EC2 Instance</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
        body { font-family: Arial, sans-serif; text-align: center; background-color: #f4f4f4; margin: 0; padding: 0; }
        header { background-color: #232f3e; color: white; padding: 40px 0; }
        main { padding: 50px; }
        h1 { font-size: 2.5rem; }
        p { font-size: 1.2rem; }
        footer { background-color: #ddd; padding: 20px 0; font-size: 0.9rem; }
    </style>
</head>
<body>
    <header>
        <h1>Welcome to My EC2 Instance</h1>
    </header>
    <main>
        <p>This is a sample welcome page hosted on an Amazon EC2 instance.</p>
        <p>You have successfully launched a web server!</p>
    </main>
    <footer>
        &copy; 2025 AWS in a Nutshell!
    </footer>
</body>
</html>
EOF

chmod 644 /var/www/html/index.html || true
