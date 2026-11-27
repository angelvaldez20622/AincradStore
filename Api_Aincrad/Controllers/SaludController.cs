using Api_Aincrad.Repositories;
using Microsoft.AspNetCore.Mvc;

namespace Api_Aincrad.Controllers;

[ApiController]
[Route("api/salud")]
public class SaludController : ControllerBase
{
    private readonly SaludRepository _repo;

    public SaludController(SaludRepository repo)
    {
        _repo = repo;
    }

    [HttpGet]
    public async Task<IActionResult> Get()
    {
        var ok = await _repo.ObtenerSalud();
        return Ok(new { servidor = "ok", baseDeDatos = ok == 1 ? "ok" : "error" });
    }
}
