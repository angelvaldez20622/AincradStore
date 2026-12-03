using Api_Aincrad.Models;
using Api_Aincrad.Repositories;

namespace Api_Aincrad.Services;

public class PedidoService
{
    private readonly PedidoRepository _repo;
    private readonly CorreoService _correo;

    public PedidoService(PedidoRepository repo, CorreoService correo)
    {
        _repo = repo;
        _correo = correo;
    }

    private static readonly string[] Envios = { "estandar", "express", "recoger" };
    private static readonly string[] Pagos = { "tarjeta", "mercadopago", "paypal", "transferencia" };

    private static void ValidarLineas(List<PedidoLinea> items)
    {
        if (items.Count == 0 || items.Any(i => i.Cantidad < 1 || i.Cantidad > 20))
            throw new ArgumentException("Carrito no válido");
        if (items.Select(i => i.Id).Distinct().Count() != items.Count)
            throw new ArgumentException("Hay productos repetidos en el carrito");
    }

    public Task<Cotizacion> Cotizar(int? idUsuario, PedidoCotizar c)
    {
        if (!Envios.Contains(c.MetodoEnvio)) throw new ArgumentException("Método de envío no válido");
        if (c.Cupon is { Length: > 30 }) throw new ArgumentException("Cupón no válido");
        ValidarLineas(c.Items);
        return _repo.Cotizar(idUsuario, c);
    }

    public async Task<string> Crear(int? idUsuario, PedidoCrear p)
    {
        if (!Envios.Contains(p.MetodoEnvio) || !Pagos.Contains(p.MetodoPago))
            throw new ArgumentException("Método de envío o pago no válido");
        if (string.IsNullOrWhiteSpace(p.Correo) || !p.Correo.Contains('@'))
            throw new ArgumentException("Correo no válido");
        if (p.Cupon is { Length: > 30 }) throw new ArgumentException("Cupón no válido");
        ValidarLineas(p.Items);

        var numero = await _repo.Crear(idUsuario, p);
        await NotificarEnSegundoPlano(numero, false);
        return numero;
    }

    public Task<Pedido?> Obtener(string numero) => _repo.Obtener(numero);
    public Task<IEnumerable<Pedido>> DeUsuario(int id) => _repo.DeUsuario(id);

    // Si la cuenta aún no tiene datos guardados, devuelve campos vacíos
    public async Task<DatosEnvio> DatosEnvio(int idUsuario) =>
        await _repo.DatosEnvio(idUsuario) ?? new DatosEnvio();

    // Pasarela SIMULADA. Con credenciales reales, aquí se crea/consulta el cobro en Mercado Pago o PayPal.
    public async Task Pagar(string numero)
    {
        var pedido = await _repo.Obtener(numero) ?? throw new ArgumentException("Pedido no encontrado");
        if (pedido.MetodoPago == "transferencia")
            throw new ArgumentException("Las transferencias se confirman al recibir el depósito");
        await _repo.Pagar(numero, $"SIM-{Guid.NewGuid().ToString("N")[..10].ToUpper()}");
        await NotificarEnSegundoPlano(numero, true);
    }

    // Manda el correo sin hacer esperar al cliente. Si algo falla, la compra no se ve afectada.
    private async Task NotificarEnSegundoPlano(string numero, bool pagado)
{
    try
    {
        Pedido pedido = await _repo.Obtener(numero);
        if (pedido == null)
        {
            return;
        }

        Task tarea;
        if (pagado)
        {
            tarea = Task.Run(() => _correo.PagoConfirmado(pedido));
        }
        else
        {
            tarea = Task.Run(() => _correo.PedidoRecibido(pedido));
        }
    }
    catch
    {
        // el correo nunca debe impedir una compra
    }
}
}