using Api_Aincrad.Services;
using Microsoft.AspNetCore.Mvc;

namespace Api_Aincrad.Controllers;

[ApiController]
[Route("api/catalogos")]
public class CatalogosController : ControllerBase
{
    private readonly CatalogoService _service;

    public CatalogosController(CatalogoService service)
    {
        _service = service;
    }

    [HttpGet("categorias")]
    public async Task<IActionResult> Categorias() => Ok(await _service.Categorias());

    [HttpGet("plataformas")]
    public async Task<IActionResult> Plataformas() => Ok(await _service.Plataformas());
}
