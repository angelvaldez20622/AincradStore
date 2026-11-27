using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using MySqlConnector;
using Api_Aincrad.Models;
using Api_Aincrad.Services;

namespace Api_Aincrad.Controllers;

[ApiController]
[Route("api/ofertas")]
public class OfertasController : ControllerBase
{
    private readonly OfertaService _svc;
    public OfertasController(OfertaService svc) { _svc = svc; }

    private async Task<IActionResult> Ejecutar(Func<Task<IActionResult>> accion)
    {
        try { return await accion(); }
        catch (MySqlException e) when (e.SqlState == "45000") { return BadRequest(new { mensaje = e.Message }); }
        catch (ImagenInvalidaException e) { return BadRequest(new { mensaje = e.Message }); }
        catch (ImagenNoSubidaException e) { return StatusCode(502, new { mensaje = e.Message }); }
    }

    // ---------------- Público ----------------

    [HttpGet("hoy"), AllowAnonymous]
    public async Task<IActionResult> Hoy() => Ok(await _svc.Hoy());

    // ---------------- Solo administradores ----------------

    [HttpGet, Authorize(Roles = "admin")]
    public async Task<IActionResult> Listar() => Ok(await _svc.Admin());

    [HttpPost, Authorize(Roles = "admin")]
    public Task<IActionResult> Crear([FromBody] OfertaDiaGuardarDto dto) =>
        Ejecutar(async () => Ok(new { id = await _svc.Guardar(null, dto) }));

    [HttpPut("{id:int}"), Authorize(Roles = "admin")]
    public Task<IActionResult> Actualizar(int id, [FromBody] OfertaDiaGuardarDto dto) =>
        Ejecutar(async () => Ok(new { id = await _svc.Guardar(id, dto) }));

    [HttpDelete("{id:int}"), Authorize(Roles = "admin")]
    public Task<IActionResult> Eliminar(int id) =>
        Ejecutar(async () => { await _svc.Eliminar(id); return NoContent(); });

    // multipart/form-data con un archivo en el campo "archivo"
    [HttpPost("{id:int}/imagen"), Authorize(Roles = "admin")]
    public Task<IActionResult> SubirImagen(int id, [FromForm] IFormFile archivo) =>
        Ejecutar(async () => Ok(new { url = await _svc.SubirImagen(id, archivo) }));

    [HttpDelete("{id:int}/imagen"), Authorize(Roles = "admin")]
    public Task<IActionResult> QuitarImagen(int id) =>
        Ejecutar(async () => { await _svc.QuitarImagen(id); return NoContent(); });
}