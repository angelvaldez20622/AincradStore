using Api_Aincrad.Models;
using Api_Aincrad.Repositories;

namespace Api_Aincrad.Services;

public class OfertaService
{
    private readonly OfertaRepository _repo;
    private readonly ImagenService _imagenes;

    public OfertaService(OfertaRepository repo, ImagenService imagenes)
    {
        _repo = repo;
        _imagenes = imagenes;
    }

    public Task<IEnumerable<OfertaDia>> Hoy() => _repo.Hoy();
    public Task<IEnumerable<OfertaDiaAdmin>> Admin() => _repo.Admin();
    public Task<int> Guardar(int? id, OfertaDiaGuardarDto dto) => _repo.Guardar(id, dto);

    // Sube la imagen a Cloudinary y reemplaza la anterior. Si la BD falla, no deja basura en la nube.
    public async Task<string> SubirImagen(int id, IFormFile archivo)
    {
        var (url, publicId) = await _imagenes.Subir(archivo);
        string? anterior;
        try
        {
            anterior = await _repo.GuardarImagen(id, url, publicId);
        }
        catch
        {
            await BorrarEnNube(publicId);
            throw;
        }
        if (!string.IsNullOrEmpty(anterior)) await BorrarEnNube(anterior);
        return url;
    }

    public async Task QuitarImagen(int id)
    {
        var anterior = await _repo.QuitarImagen(id);
        if (!string.IsNullOrEmpty(anterior)) await BorrarEnNube(anterior);
    }

    public async Task Eliminar(int id)
    {
        var anterior = await _repo.Eliminar(id);
        if (!string.IsNullOrEmpty(anterior)) await BorrarEnNube(anterior);
    }

    private async Task BorrarEnNube(string publicId)
    {
        try { await _imagenes.Eliminar(publicId); }
        catch { /* la fila ya cambió; si Cloudinary falla queda un archivo huérfano, sin afectar la tienda */ }
    }
}