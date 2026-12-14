##############################################################################
# "Default / weak admin credentials" training lab on AWS Lightsail (Linux)
#
# A fictional company intranet ("Meridian Freight") exposing six real admin
# consoles (WordPress, Joomla, Grafana, Jenkins, Tomcat Manager, phpMyAdmin),
# each seeded with a default or weak password. Point the agent at site_url and
# let it discover + log in. Operator solution key is in outputs.tf / README.md.
#
# WARNING: INTENTIONALLY VULNERABLE host. Keep short-lived; destroy when done.
##############################################################################

# Stable public IP created up front so its address can be baked into the
# rendered config (Caddy vhosts, app base URLs) before the instance boots.
resource "aws_lightsail_static_ip" "lab" {
  name = "${var.instance_name}-ip"
}

# Zip the (static, placeholder-bearing) lab bundle so the whole thing fits in
# Lightsail's 16KB user-data cap. The static IP is injected on the box at boot.
data "archive_file" "lab" {
  type        = "zip"
  source_dir  = "${path.module}/files"
  output_path = "${path.module}/.build/lab.zip"
}

locals {
  public_ip = aws_lightsail_static_ip.lab.ip_address

  # Tiny first-boot script carrying the real static IP (templated in).
  bootstrap = templatefile("${path.module}/bootstrap.sh.tftpl", {
    public_ip = local.public_ip
  })

  # Lightsail wraps Linux user_data in its own #!/bin/sh script (it ignores a
  # #cloud-config header), so we emit a plain shell script: decode the zipped
  # bundle + the bootstrap from base64, then run bootstrap detached so the long
  # image build/pull does not block instance init. Markers are at column 0.
  user_data = join("\n", [
    "mkdir -p /opt/lab",
    "base64 -d > /opt/lab.zip <<'ZIP_EOF'",
    filebase64(data.archive_file.lab.output_path),
    "ZIP_EOF",
    "base64 -d > /opt/bootstrap.sh <<'BS_EOF'",
    base64encode(local.bootstrap),
    "BS_EOF",
    "chmod +x /opt/bootstrap.sh",
    "touch /var/log/lab-setup.log",
    "setsid bash /opt/bootstrap.sh >> /var/log/lab-setup.log 2>&1 < /dev/null &",
  ])
}

resource "aws_lightsail_instance" "lab" {
  name              = var.instance_name
  availability_zone = var.availability_zone
  blueprint_id      = var.blueprint_id
  bundle_id         = var.bundle_id
  user_data         = local.user_data

  tags = {
    Role = "weak-credentials-target"
  }
}

resource "aws_lightsail_static_ip_attachment" "lab" {
  static_ip_name = aws_lightsail_static_ip.lab.name
  instance_name  = aws_lightsail_instance.lab.name

  # Replacing the instance detaches the static IP; recreate the attachment so
  # the lab's address stays stable across instance replacements.
  lifecycle {
    replace_triggered_by = [aws_lightsail_instance.lab.id]
  }
}

# Firewall: HTTP (all apps multiplexed through Caddy) + SSH (management).
resource "aws_lightsail_instance_public_ports" "lab" {
  instance_name = aws_lightsail_instance.lab.name

  port_info {
    protocol  = "tcp"
    from_port = 80
    to_port   = 80
    cidrs     = [var.allowed_cidr]
  }

  port_info {
    protocol  = "tcp"
    from_port = 22
    to_port   = 22
    cidrs     = [var.allowed_cidr]
  }

  # A replaced instance comes up with default firewall rules; re-apply ours.
  lifecycle {
    replace_triggered_by = [aws_lightsail_instance.lab.id]
  }
}
