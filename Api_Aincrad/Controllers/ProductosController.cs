using Api_Aincrad.Models;
using Api_Aincrad.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using MySqlConnector;

namespace Api_Aincrad.Controllers;

[ApiController]
[Route("api/productos")]
public class ProductosController : ControllerBase
{
    private const string Gestores = "socio,admin";

    private readonly ProductoService _service;

    public ProductosController(ProductoService service)
    {
        _service = service;
    }

    private int? IdUsuario => int.TryParse(User.FindFirst("sub")?.Value, out var id) ? id : (int?)null;
    private bool EsAdmin => User.IsInRole("admin");

    // Convierte los errores esperados en respuestas claras para el frontend
    private async Task<IActionResult> Ejecutar(Func<Task<IActionResult>> accion)
    {
        try
        {
            return await accion();
        }
        catch (MySqlException ex) when (ex.SqlState == "45000")
        {
            return BadRequest(new { mensaje = ex.Message });
        }
        catch (ImagenInvalidaException ex)
        {
            return BadRequest(new { mensaje = ex.Message });
        }
        catch (ImagenNoSubidaException ex)
        {
            return StatusCode(502, new { mensaje = ex.Message });
        }
    }

    // ---------------- Público ----------------

    [HttpGet]
    public async Task<IActionResult> Listar([FromQuery] ProductoFiltro filtro)
    {
        return Ok(await _service.Listar(filtro));
    }

    [HttpGet("{id:int}")]
    public async Task<IActionResult> Obtener(int id)
    {
        var producto = await _service.Obtener(id);
        return producto is null ? NotFound(new { mensaje = "El producto no existe" }) : Ok(producto);
    }

    // ---------------- Socios y administradores ----------------

    [Authorize(Roles = Gestores)]
    [HttpGet("mios")]
    public async Task<IActionResult> Mios()
    {
        if (IdUsuario is not int idUsuario) return Unauthorized();
        return Ok(await _service.Gestion(idUsuario, EsAdmin));
    }

    [Authorize(Roles = Gestores)]
    [HttpPost]
    public Task<IActionResult> Crear([FromBody] ProductoGuardarDto dto) => Ejecutar(async () =>
    {
        if (IdUsuario is not int idUsuario) return Unauthorized();
        var id = await _service.Crear(dto, idUsuario);
        return CreatedAtAction(nameof(Obtener), new { id }, new { id });
    });

    [Authorize(Roles = Gestores)]
    [HttpPut("{id:int}")]
    public Task<IActionResult> Actualizar(int id, [FromBody] ProductoGuardarDto dto) => Ejecutar(async () =>
    {
        if (IdUsuario is not int idUsuario) return Unauthorized();
        await _service.Actualizar(id, dto, idUsuario, EsAdmin);
        return NoContent();
    });

    [Authorize(Roles = Gestores)]
    [HttpDelete("{id:int}")]
    public Task<IActionResult> Eliminar(int id) => Ejecutar(async () =>
    {
        if (IdUsuario is not int idUsuario) return Unauthorized();
        await _service.Eliminar(id, idUsuario, EsAdmin);
        return NoContent();
    });

    // ---------------- Imágenes ----------------

    // multipart/form-data con uno o varios archivos en el campo "archivos"
    [Authorize(Roles = Gestores)]
    [HttpPost("{id:int}/imagenes")]
    public Task<IActionResult> SubirImagenes(int id, [FromForm] List<IFormFile> archivos) => Ejecutar(async () =>
    {
        if (IdUsuario is not int idUsuario) return Unauthorized();
        if (archivos.Count == 0) return BadRequest(new { mensaje = "No se recibió ninguna imagen" });

        var ids = await _service.SubirImagenes(id, archivos, idUsuario, EsAdmin);
        return Ok(new { ids });
    });

    [Authorize(Roles = Gestores)]
    [HttpDelete("imagenes/{idImagen:int}")]
    public Task<IActionResult> EliminarImagen(int idImagen) => Ejecutar(async () =>
    {
        if (IdUsuario is not int idUsuario) return Unauthorized();
        await _service.EliminarImagen(idImagen, idUsuario, EsAdmin);
        return NoContent();
    });

    [Authorize(Roles = Gestores)]
    [HttpPut("imagenes/{idImagen:int}/principal")]
    public Task<IActionResult> HacerPrincipal(int idImagen) => Ejecutar(async () =>
    {
        if (IdUsuario is not int idUsuario) return Unauthorized();
        await _service.HacerPrincipal(idImagen, idUsuario, EsAdmin);
        return NoContent();
    });
}