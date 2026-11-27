using Api_Aincrad.Models;
using Api_Aincrad.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using MySqlConnector;

namespace Api_Aincrad.Controllers;

[ApiController]
[Route("api/auth")]
public class AuthController : ControllerBase
{
    private readonly AuthService _service;

    public AuthController(AuthService service)
    {
        _service = service;
    }

    [HttpPost("registro")]
    public async Task<IActionResult> Registrar([FromBody] RegistroDto dto)
    {
        try
        {
            return Ok(await _service.Registrar(dto));
        }
        catch (MySqlException ex) when (ex.SqlState == "45000")
        {
            return BadRequest(new { mensaje = ex.Message });
        }
        catch (MySqlException ex) when (ex.ErrorCode == MySqlErrorCode.DuplicateKeyEntry)
        {
            return BadRequest(new { mensaje = "El correo ya está registrado" });
        }
    }

    [HttpPost("login")]
    public async Task<IActionResult> Login([FromBody] LoginDto dto)
    {
        var respuesta = await _service.Login(dto);
        return respuesta is null
            ? Unauthorized(new { mensaje = "Correo o contraseña incorrectos" })
            : Ok(respuesta);
    }

    [Authorize]
    [HttpGet("perfil")]
    public async Task<IActionResult> Perfil()
    {
        if (!int.TryParse(User.FindFirst("sub")?.Value, out var id)) return Unauthorized();
        var respuesta = await _service.Renovar(id);
        return respuesta is null ? Unauthorized() : Ok(respuesta);
    }
}