using Api_Aincrad.Models;
using Api_Aincrad.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using MySqlConnector;

namespace Api_Aincrad.Controllers;

[ApiController]
[Route("api/socios")]
public class SociosController : ControllerBase
{
    private readonly SocioService _service;

    public SociosController(SocioService service)
    {
        _service = service;
    }

    private int? IdUsuario => int.TryParse(User.FindFirst("sub")?.Value, out var id) ? id : (int?)null;

    [Authorize]
    [HttpPost("solicitud")]
    public async Task<IActionResult> Solicitar([FromBody] SolicitudSocioDto dto)
    {
        if (IdUsuario is not int idUsuario) return Unauthorized();
        try
        {
            var id = await _service.Solicitar(idUsuario, dto.Motivo.Trim());
            return Ok(new { id });
        }
        catch (MySqlException ex) when (ex.SqlState == "45000")
        {
            return BadRequest(new { mensaje = ex.Message });
        }
    }

    [Authorize]
    [HttpGet("solicitud/mia")]
    public async Task<IActionResult> Mia()
    {
        if (IdUsuario is not int idUsuario) return Unauthorized();
        return Ok(await _service.MiSolicitud(idUsuario)); // sin solicitud responde 204
    }

    [Authorize(Roles = "admin")]
    [HttpGet("solicitudes")]
    public async Task<IActionResult> Listar([FromQuery] string? estado)
    {
        return Ok(await _service.Listar(estado));
    }

    [Authorize(Roles = "admin")]
    [HttpPut("solicitudes/{id:int}")]
    public async Task<IActionResult> Resolver(int id, [FromBody] ResolverSolicitudDto dto)
    {
        if (IdUsuario is not int idAdmin) return Unauthorized();
        try
        {
            await _service.Resolver(id, dto.Aprobar, idAdmin);
            return NoContent();
        }
        catch (MySqlException ex) when (ex.SqlState == "45000")
        {
            return BadRequest(new { mensaje = ex.Message });
        }
    }
}