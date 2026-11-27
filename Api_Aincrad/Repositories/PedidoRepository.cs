using System.Data;
using System.Text.Json;
using Dapper;
using MySqlConnector;
using Api_Aincrad.Models;

namespace Api_Aincrad.Repositories;

public class PedidoRepository
{
    private readonly string _cs;
    public PedidoRepository(IConfiguration config) { _cs = config.GetConnectionString("Default")!; }

    private static string ItemsJson(IEnumerable<PedidoLinea> items) =>
        JsonSerializer.Serialize(items.Select(i => new { id = i.Id, cantidad = i.Cantidad }));

    public async Task<Cotizacion> Cotizar(int? idUsuario, PedidoCotizar c)
    {
        using var db = new MySqlConnection(_cs);
        return await db.QuerySingleAsync<Cotizacion>("sp_pedido_cotizar", new
        {
            p_items = ItemsJson(c.Items),
            p_metodo_envio = c.MetodoEnvio,
            p_cupon = c.Cupon,
            p_correo = c.Correo ?? "",
            p_id_usuario = idUsuario
        }, commandType: CommandType.StoredProcedure);
    }

    public async Task<string> Crear(int? idUsuario, PedidoCrear p)
    {
        using var db = new MySqlConnection(_cs);
        return await db.QuerySingleAsync<string>("sp_pedido_crear", new
        {
            p_id_usuario = idUsuario, p_correo = p.Correo, p_nombre = p.Nombre, p_telefono = p.Telefono,
            p_direccion = p.Direccion, p_ciudad = p.Ciudad, p_estado_envio = p.EstadoEnvio, p_cp = p.Cp,
            p_metodo_envio = p.MetodoEnvio, p_metodo_pago = p.MetodoPago,
            p_cupon = p.Cupon, p_items = ItemsJson(p.Items)
        }, commandType: CommandType.StoredProcedure);
    }

    public async Task<Pedido?> Obtener(string numero)
    {
        using var db = new MySqlConnection(_cs);
        using var multi = await db.QueryMultipleAsync("sp_pedido_obtener", new { p_numero = numero },
            commandType: CommandType.StoredProcedure);
        var pedido = await multi.ReadFirstOrDefaultAsync<Pedido>();
        if (pedido != null) pedido.Items = (await multi.ReadAsync<PedidoItem>()).ToList();
        return pedido;
    }

    public async Task<IEnumerable<Pedido>> DeUsuario(int idUsuario)
    {
        using var db = new MySqlConnection(_cs);
        return await db.QueryAsync<Pedido>("sp_pedidos_usuario", new { p_id_usuario = idUsuario },
            commandType: CommandType.StoredProcedure);
    }

    public async Task<DatosEnvio?> DatosEnvio(int idUsuario)
    {
        using var db = new MySqlConnection(_cs);
        return await db.QuerySingleOrDefaultAsync<DatosEnvio>("sp_datos_envio_obtener",
            new { p_id_usuario = idUsuario }, commandType: CommandType.StoredProcedure);
    }

    public async Task Pagar(string numero, string referencia)
    {
        using var db = new MySqlConnection(_cs);
        await db.ExecuteAsync("sp_pedido_pagar", new { p_numero = numero, p_referencia = referencia },
            commandType: CommandType.StoredProcedure);
    }
}