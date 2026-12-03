using System.Globalization;
using System.Net;
using System.Net.Mail;
using System.Text;
using Api_Aincrad.Models;

namespace Api_Aincrad.Services;

public class CorreoService
{
    private readonly IConfiguration _config;
    private readonly ILogger<CorreoService> _log;

    public CorreoService(IConfiguration config, ILogger<CorreoService> log)
    {
        _config = config;
        _log = log;
    }

    private static readonly Dictionary<string, string> NombresEnvio = new()
    {
        ["estandar"] = "Paquetería estándar (3 a 5 días hábiles)",
        ["express"] = "Express (1 a 2 días hábiles)",
        ["recoger"] = "Recoger en persona",
    };

    private static readonly Dictionary<string, string> NombresPago = new()
    {
        ["tarjeta"] = "Tarjeta de crédito o débito",
        ["mercadopago"] = "Mercado Pago",
        ["paypal"] = "PayPal",
        ["transferencia"] = "Transferencia (SPEI)",
    };

    private static string Dinero(decimal v) => "$" + v.ToString("N2", CultureInfo.InvariantCulture);

    // Todo lo que escribe el cliente se codifica para que no pueda meter HTML en el correo
    private static string H(string? s) => WebUtility.HtmlEncode(s ?? "");

    private static string Etiqueta(Dictionary<string, string> d, string clave) =>
        d.TryGetValue(clave, out var v) ? v : clave;

    // ---------- Correos ----------

    public Task PedidoRecibido(Pedido p)
    {
        string bloque;
        if (p.MetodoPago == "transferencia")
        {
            var clabe = _config["Correo:Clabe"];
            bloque =
                "<p style='margin:0 0 8px'>Para completar tu compra, haz una transferencia (SPEI) por <b>" + Dinero(p.Total) +
                "</b> usando <b>" + H(p.Numero) + "</b> como concepto.</p>" +
                (string.IsNullOrWhiteSpace(clabe) ? "" : "<p style='margin:0 0 8px'>CLABE: <b>" + H(clabe) + "</b></p>") +
                "<p style='margin:0;color:#52607a;font-size:13px'>Despachamos tu pedido cuando veamos el depósito.</p>";
        }
        else
        {
            bloque =
                "<p style='margin:0 0 12px'>Tu pedido está <b>pendiente de pago</b>. Puedes completarlo aquí:</p>" +
                Boton(UrlPedido(p), "Pagar mi pedido");
        }

        return Enviar(p.Correo, "Recibimos tu pedido " + p.Numero,
            Plantilla(p, "¡Gracias por tu compra!", "recibimos tu pedido.", bloque));
    }

    public Task PagoConfirmado(Pedido p)
    {
        var bloque =
            "<p style='margin:0 0 12px'>Confirmamos tu pago. Ya estamos preparando tu pedido.</p>" +
            (string.IsNullOrWhiteSpace(p.ReferenciaPago) ? "" : "<p style='margin:0 0 12px;color:#52607a;font-size:13px'>Referencia: " + H(p.ReferenciaPago) + "</p>") +
            Boton(UrlPedido(p), "Ver mi pedido");

        return Enviar(p.Correo, "Pago confirmado de tu pedido " + p.Numero,
            Plantilla(p, "¡Pago confirmado!", "recibimos tu pago.", bloque));
    }

    // ---------- Armado del correo ----------

    private string UrlPedido(Pedido p)
    {
        var tienda = (_config["Correo:UrlTienda"] ?? "http://localhost:5173").TrimEnd('/');
        return tienda + "/pedido/" + Uri.EscapeDataString(p.Numero) +
               "?correo=" + Uri.EscapeDataString(p.Correo) + "&origen=correo";
    }

    private static string Boton(string url, string texto) =>
        "<p style='margin:0'><a href='" + H(url) + "' style='display:inline-block;background:#c6f35c;color:#0d1500;" +
        "padding:12px 20px;border-radius:10px;text-decoration:none;font-weight:bold'>" + H(texto) + "</a></p>";

    private static string Plantilla(Pedido p, string titulo, string intro, string bloqueEstado)
    {
        var sb = new StringBuilder();
        sb.Append("<div style='background:#f4f6fb;padding:24px 12px;font-family:Arial,Helvetica,sans-serif;color:#1b2438'>");
        sb.Append("<table role='presentation' width='100%' cellpadding='0' cellspacing='0' style='max-width:560px;margin:0 auto;background:#ffffff;border-radius:14px;overflow:hidden'>");
        sb.Append("<tr><td style='background:#0a0f1c;padding:20px 24px;font-size:20px;font-weight:bold;color:#c6f35c'>Aincrad-Store</td></tr>");
        sb.Append("<tr><td style='padding:24px'>");
        sb.Append("<h1 style='margin:0 0 8px;font-size:22px'>" + H(titulo) + "</h1>");
        sb.Append("<p style='margin:0 0 16px;color:#52607a'>Hola " + H(p.Nombre) + ", " + H(intro) + "</p>");
        sb.Append("<p style='margin:0 0 16px'>Número de pedido: <b>" + H(p.Numero) + "</b></p>");
        sb.Append(bloqueEstado);

        sb.Append("<table width='100%' cellpadding='6' cellspacing='0' style='border-top:1px solid #e3e8f2;margin-top:16px;font-size:14px'>");
        foreach (var i in p.Items)
            sb.Append("<tr><td>" + i.Cantidad + " × " + H(i.Nombre) + "</td><td align='right'>" + Dinero(i.Precio * i.Cantidad) + "</td></tr>");
        if (p.Descuento > 0)
            sb.Append("<tr><td>Cupón " + H(p.CuponCodigo) + "</td><td align='right'>−" + Dinero(p.Descuento) + "</td></tr>");
        sb.Append("<tr><td>Envío</td><td align='right'>" + (p.CostoEnvio > 0 ? Dinero(p.CostoEnvio) : "Gratis") + "</td></tr>");
        sb.Append("<tr><td style='border-top:1px solid #e3e8f2;font-size:16px'><b>Total</b></td>" +
                  "<td align='right' style='border-top:1px solid #e3e8f2;font-size:16px'><b>" + Dinero(p.Total) + "</b></td></tr>");
        sb.Append("</table>");

        sb.Append("<p style='margin:16px 0 4px;font-weight:bold'>Envío</p>");
        sb.Append("<p style='margin:0;color:#52607a;font-size:14px'>" + H(Etiqueta(NombresEnvio, p.MetodoEnvio)) + "<br>" +
                  H(p.Nombre) + "<br>" + H(p.Direccion) + ", " + H(p.Ciudad) + ", " + H(p.EstadoEnvio) + " " + H(p.Cp) +
                  "<br>Tel. " + H(p.Telefono) + "</p>");
        sb.Append("<p style='margin:16px 0 4px;font-weight:bold'>Pago</p>");
        sb.Append("<p style='margin:0;color:#52607a;font-size:14px'>" + H(Etiqueta(NombresPago, p.MetodoPago)) + "</p>");
        sb.Append("</td></tr>");
        sb.Append("<tr><td style='padding:16px 24px;background:#f4f6fb;font-size:12px;color:#8090ab'>" +
                  "Recibes este correo porque hiciste un pedido en Aincrad-Store. Guarda tu número de pedido para consultarlo.</td></tr>");
        sb.Append("</table></div>");
        return sb.ToString();
    }

    // ---------- Envío SMTP ----------

    private async Task Enviar(string para, string asunto, string html)
    {
        try
        {
            var host = _config["Correo:Host"];
            var usuario = _config["Correo:Usuario"];
            var clave = _config["Correo:Clave"];

            if (string.IsNullOrWhiteSpace(host) || string.IsNullOrWhiteSpace(usuario) || string.IsNullOrWhiteSpace(clave))
            {
                _log.LogWarning("Correo no configurado: no se envió '{Asunto}' a {Para}", asunto, para);
                return;
            }

            var puerto = int.TryParse(_config["Correo:Puerto"], out var pt) ? pt : 587;
            var nombre = _config["Correo:NombreRemitente"] ?? "Aincrad-Store";

            using var mensaje = new MailMessage
            {
                From = new MailAddress(usuario, nombre, Encoding.UTF8),
                Subject = asunto,
                SubjectEncoding = Encoding.UTF8,
                Body = html,
                BodyEncoding = Encoding.UTF8,
                IsBodyHtml = true,
            };
            mensaje.To.Add(new MailAddress(para));

            using var smtp = new SmtpClient(host, puerto)
            {
                EnableSsl = true,
                Credentials = new NetworkCredential(usuario, clave),
                Timeout = 15000,
            };
            await smtp.SendMailAsync(mensaje);
            _log.LogInformation("Correo '{Asunto}' enviado a {Para}", asunto, para);
        }
        catch (Exception e)
        {
            // Un fallo de correo nunca debe afectar la compra
            _log.LogError(e, "No se pudo enviar el correo '{Asunto}' a {Para}", asunto, para);
        }
    }
}