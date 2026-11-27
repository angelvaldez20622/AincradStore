using Api_Aincrad.Models;
using Api_Aincrad.Repositories;

namespace Api_Aincrad.Services;

public class ProductoService
{
    private readonly ProductoRepository _repo;
    private readonly ImagenService _imagenes;

    public ProductoService(ProductoRepository repo, ImagenService imagenes)
    {
        _repo = repo;
        _imagenes = imagenes;
    }

    public Task<IEnumerable<Producto>> Listar(ProductoFiltro filtro) => _repo.Listar(filtro);
    public Task<Producto?> Obtener(int id) => _repo.Obtener(id);

    public Task<IEnumerable<Producto>> Gestion(int idUsuario, bool esAdmin) => _repo.Gestion(idUsuario, esAdmin);

    public Task<int> Crear(ProductoGuardarDto dto, int idVendedor) =>
        _repo.Crear(dto, ACsv(dto.Plataformas), idVendedor);

    public Task Actualizar(int id, ProductoGuardarDto dto, int idUsuario, bool esAdmin) =>
        _repo.Actualizar(id, dto, ACsv(dto.Plataformas), idUsuario, esAdmin);

    public Task Eliminar(int id, int idUsuario, bool esAdmin) => _repo.Eliminar(id, idUsuario, esAdmin);

    // Sube cada archivo a Cloudinary y guarda su URL. Si la BD rechaza la imagen
    // (sin permiso, máximo de 6...), la borra de Cloudinary para no dejar basura.
    public async Task<List<int>> SubirImagenes(
        int idProducto, IEnumerable<IFormFile> archivos, int idUsuario, bool esAdmin)
    {
        var ids = new List<int>();
        foreach (var archivo in archivos)
        {
            var (url, publicId) = await _imagenes.Subir(archivo);
            try
            {
                ids.Add(await _repo.AgregarImagen(idProducto, url, publicId, idUsuario, esAdmin));
            }
            catch
            {
                await _imagenes.Eliminar(publicId);
                throw;
            }
        }
        return ids;
    }

    public async Task EliminarImagen(int idImagen, int idUsuario, bool esAdmin)
    {
        var publicId = await _repo.EliminarImagen(idImagen, idUsuario, esAdmin);
        try
        {
            await _imagenes.Eliminar(publicId);
        }
        catch
        {
            // La fila ya se borró de la BD; si Cloudinary falla, queda un archivo huérfano
            // en la nube pero el artículo ya no la muestra.
        }
    }

    public Task HacerPrincipal(int idImagen, int idUsuario, bool esAdmin) =>
        _repo.HacerPrincipal(idImagen, idUsuario, esAdmin);

    // [1, 4] -> "1,4" (formato que espera el procedimiento almacenado)
    private static string ACsv(IEnumerable<int> ids) => string.Join(",", ids.Distinct());
}