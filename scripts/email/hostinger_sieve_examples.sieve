require ["fileinto", "imap4flags", "copy", "vacation", "redirect"];

# GitHub → INBOX/GitHub
if address :contains "From" "github.com" {
  fileinto "INBOX/GitHub";
  stop;
}

# Facturas/Invoices → INBOX/Billing
if anyof (header :contains "Subject" "Factura",
          header :contains "Subject" "Invoice") {
  fileinto "INBOX/Billing";
  stop;
}

# Ventas → INBOX/Ventas + Copia a ventas@empresa.com
if anyof (address :contains "To" "ventas@tu-dominio.com",
          header :contains "Subject" "Pedido") {
  fileinto "INBOX/Ventas";
  redirect :copy "ventas@empresa.com";
  stop;
}

# Alta prioridad: URGENTE → marcar y mover
if header :contains "Subject" "URGENTE" {
  addflag "\\Flagged";
  fileinto "INBOX/Prioridad";
  stop;
}

# Copia general a iCloud sin bucles (ajusta el correo)
if not header :contains "X-Forwarded-By" "Hostinger" {
  redirect :copy "usuario@icloud.com";
}

