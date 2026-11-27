using System.Data;
using Api_Aincrad.Models;
using Dapper;
using MySqlConnector;

namespace Api_Aincrad.Repositories;

public class ProductoRepository
{
    private readonly string _cs;

    public ProductoRepository(IConfiguration config)
    {
        _cs = config.GetConnectionString("Default")!;
    }

    public async Task<IEnumerable<Producto>> Listar(ProductoFiltro f)
    {
        using var conn = new MySqlConnection(_cs);
        return await conn.QueryAsync<Producto>("sp_productos_listar", new
        {
            p_buscar = f.Buscar,
            p_id_categoria = f.IdCategoria,
            p_id_plataforma = f.IdPlataforma,
            p_condicion = f.Condicion,
            p_precio_min = f.PrecioMin,
            p_precio_max = f.PrecioMax,
            p_solo_oferta = f.SoloOferta ? 1 : 0,
            p_orden = f.Orden
        }, commandType: CommandType.StoredProcedure);
    }

    // El procedimiento devuelve dos resultados: el artículo y sus imágenes
    public async Task<Producto?> Obtener(int id)
    {
        using var conn = new MySqlConnection(_cs);
        using var multi = await conn.QueryMultipleAsync("sp_producto_obtener",
            new { p_id = id }, commandType: CommandType.StoredProcedure);

        var producto = await multi.ReadFirstOrDefaultAsync<Producto>();
        if (producto is null) return null;

        producto.Imagenes = (await multi.ReadAsync<ProductoImagen>()).ToList();
        return producto;
    }

    public async Task<IEnumerable<Producto>> Gestion(int idUsuario, bool esAdmin)
    {
        using var conn = new MySqlConnection(_cs);
        return await conn.QueryAsync<Producto>("sp_productos_gestion_listar",
            new { p_id_usuario = idUsuario, p_es_admin = esAdmin ? 1 : 0 },
            commandType: CommandType.StoredProcedure);
    }

    public async Task<int> Crear(ProductoGuardarDto d, string plataformasCsv, int idVendedor)
    {
        using var conn = new MySqlConnection(_cs);
        return await conn.QuerySingleAsync<int>("sp_producto_crear", new
        {
            p_nombre = d.Nombre,
            p_descripcion = d.Descripcion,
            p_caracteristicas = d.Caracteristicas,
            p_id_categoria = d.IdCategoria,
            p_condicion = d.Condicion,
            p_conectividad = d.Conectividad,
            p_precio = d.Precio,
            p_precio_oferta = d.PrecioOferta,
            p_oferta_hasta = d.OfertaHasta,
            p_stock = d.Stock,
            p_plataformas = plataformasCsv,
            p_id_vendedor = idVendedor
        }, commandType: CommandType.StoredProcedure);
    }

    public async Task Actualizar(int id, ProductoGuardarDto d, string plataformasCsv, int idUsuario, bool esAdmin)
    {
        using var conn = new MySqlConnection(_cs);
        await conn.ExecuteAsync("sp_producto_actualizar", new
        {
            p_id = id,
            p_nombre = d.Nombre,
            p_descripcion = d.Descripcion,
            p_caracteristicas = d.Caracteristicas,
            p_id_categoria = d.IdCategoria,
            p_condicion = d.Condicion,
            p_conectividad = d.Conectividad,
            p_precio = d.Precio,
            p_precio_oferta = d.PrecioOferta,
            p_oferta_hasta = d.OfertaHasta,
            p_stock = d.Stock,
            p_plataformas = plataformasCsv,
            p_id_usuario = idUsuario,
            p_es_admin = esAdmin ? 1 : 0
        }, commandType: CommandType.StoredProcedure);
    }

    public async Task Eliminar(int id, int idUsuario, bool esAdmin)
    {
        using var conn = new MySqlConnection(_cs);
        await conn.ExecuteAsync("sp_producto_eliminar",
            new { p_id = id, p_id_usuario = idUsuario, p_es_admin = esAdmin ? 1 : 0 },
            commandType: CommandType.StoredProcedure);
    }

    public async Task<int> AgregarImagen(int idProducto, string url, string publicId, int idUsuario, bool esAdmin)
    {
        using var conn = new MySqlConnection(_cs);
        return await conn.QuerySingleAsync<int>("sp_producto_imagen_agregar", new
        {
            p_id_producto = idProducto,
            p_url = url,
            p_public_id = publicId,
            p_id_usuario = idUsuario,
            p_es_admin = esAdmin ? 1 : 0
        }, commandType: CommandType.StoredProcedure);
    }

    // Devuelve el public_id de Cloudinary de la imagen borrada
    public async Task<string> EliminarImagen(int idImagen, int idUsuario, bool esAdmin)
    {
        using var conn = new MySqlConnection(_cs);
        return await conn.QuerySingleAsync<string>("sp_producto_imagen_eliminar",
            new { p_id_imagen = idImagen, p_id_usuario = idUsuario, p_es_admin = esAdmin ? 1 : 0 },
            commandType: CommandType.StoredProcedure);
    }

    public async Task HacerPrincipal(int idImagen, int idUsuario, bool esAdmin)
    {
        using var conn = new MySqlConnection(_cs);
        await conn.ExecuteAsync("sp_producto_imagen_principal",
            new { p_id_imagen = idImagen, p_id_usuario = idUsuario, p_es_admin = esAdmin ? 1 : 0 },
            commandType: CommandType.StoredProcedure);
    }
}