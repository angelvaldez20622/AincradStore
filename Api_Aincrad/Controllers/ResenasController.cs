using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using MySqlConnector;
using Api_Aincrad.Models;
using Api_Aincrad.Services;

namespace Api_Aincrad.Controllers;

[ApiController]
[Route("api")]
public class ResenasController : ControllerBase
{
    private readonly ResenaService _svc;
    public ResenasController(ResenaService svc) { _svc = svc; }

    private int? UsuarioId() =>
        int.TryParse(User.FindFirst("sub")?.Value, out var id) ? id : null;

    private bool EsAdmin => User.IsInRole("admin");

    private async Task<IActionResult> Ejecutar(Func<Task<IActionResult>> accion)
    {
        try { return await accion(); }
        catch (MySqlException e) when (e.SqlState == "45000") { return BadRequest(new { mensaje = e.Message }); }
    }

    // Público: reseñas de un producto (si hay sesión, marca cuáles son tuyas)
    [HttpGet("productos/{idProducto:int}/resenas"), AllowAnonymous]
    public async Task<IActionResult> Listar(int idProducto) =>
        Ok(await _svc.Listar(idProducto, UsuarioId()));

    // ¿Ya compré este producto? ¿Ya lo califiqué?
    [HttpGet("productos/{idProducto:int}/resenas/mia"), Authorize]
    public async Task<IActionResult> Mia(int idProducto) =>
        Ok(await _svc.Mia(idProducto, UsuarioId()!.Value));

    // Crea mi reseña o actualiza la que ya tenía
    [HttpPut("productos/{idProducto:int}/resenas"), Authorize]
    public Task<IActionResult> Guardar(int idProducto, [FromBody] ResenaGuardarDto dto) =>
        Ejecutar(async () => Ok(await _svc.Guardar(idProducto, UsuarioId()!.Value, dto)));

    [HttpDelete("resenas/{id:int}"), Authorize]
    public Task<IActionResult> Eliminar(int id) =>
        Ejecutar(async () => Ok(await _svc.Eliminar(id, UsuarioId()!.Value, EsAdmin)));
}