using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using MySqlConnector;
using Api_Aincrad.Models;
using Api_Aincrad.Services;

namespace Api_Aincrad.Controllers;

[ApiController]
[Route("api/pedidos")]
public class PedidosController : ControllerBase
{
    private readonly PedidoService _svc;
    public PedidosController(PedidoService svc) { _svc = svc; }

    private int? UsuarioId() =>
        int.TryParse(User.FindFirst("sub")?.Value, out var id) ? id : null;

    private async Task<IActionResult> Ejecutar(Func<Task<IActionResult>> accion)
    {
        try { return await accion(); }
        catch (ArgumentException e) { return BadRequest(new { mensaje = e.Message }); }
        catch (MySqlException e) when (e.SqlState == "45000") { return BadRequest(new { mensaje = e.Message }); }
    }

    [HttpPost("cotizar"), AllowAnonymous]
    public Task<IActionResult> Cotizar(PedidoCotizar body) =>
        Ejecutar(async () => Ok(await _svc.Cotizar(UsuarioId(), body)));

    // Con sesión iniciada, el pedido queda guardado en la cuenta (id_usuario sale del token)
    [HttpPost, AllowAnonymous]
    public Task<IActionResult> Crear(PedidoCrear body) =>
        Ejecutar(async () => Ok(new { numero = await _svc.Crear(UsuarioId(), body) }));

    [HttpGet("{numero}"), AllowAnonymous]
    public async Task<IActionResult> Obtener(string numero, [FromQuery] string? correo)
    {
        var p = await _svc.Obtener(numero);

        // Lo puede ver: su dueño (con sesión) o quien conozca número + correo (invitados)
        var esDueno = p?.IdUsuario != null && p.IdUsuario == UsuarioId();
        var coincideCorreo = p != null && !string.IsNullOrWhiteSpace(correo)
            && string.Equals(p.Correo, correo, StringComparison.OrdinalIgnoreCase);

        if (p == null || !(esDueno || coincideCorreo))
            return NotFound(new { mensaje = "Pedido no encontrado" });
        return Ok(p);
    }

    [HttpGet("mis"), Authorize]
    public async Task<IActionResult> Mis() => Ok(await _svc.DeUsuario(UsuarioId()!.Value));

    // Teléfono y dirección de la última compra de esta cuenta (para rellenar el checkout)
    [HttpGet("datos-envio"), Authorize]
    public async Task<IActionResult> DatosEnvio() => Ok(await _svc.DatosEnvio(UsuarioId()!.Value));

    [HttpPost("{numero}/pagar"), AllowAnonymous]
    public Task<IActionResult> Pagar(string numero) =>
        Ejecutar(async () => { await _svc.Pagar(numero); return Ok(new { ok = true }); });
}