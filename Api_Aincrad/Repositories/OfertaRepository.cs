using System.Data;
using Dapper;
using MySqlConnector;
using Api_Aincrad.Models;

namespace Api_Aincrad.Repositories;

public class OfertaRepository
{
    private readonly string _cs;
    public OfertaRepository(IConfiguration config) { _cs = config.GetConnectionString("Default")!; }

    public async Task<IEnumerable<OfertaDia>> Hoy()
    {
        using var db = new MySqlConnection(_cs);
        return await db.QueryAsync<OfertaDia>("sp_ofertas_dia_listar", commandType: CommandType.StoredProcedure);
    }

    public async Task<IEnumerable<OfertaDiaAdmin>> Admin()
    {
        using var db = new MySqlConnection(_cs);
        return await db.QueryAsync<OfertaDiaAdmin>("sp_ofertas_dia_admin_listar", commandType: CommandType.StoredProcedure);
    }

    public async Task<int> Guardar(int? id, OfertaDiaGuardarDto d)
    {
        using var db = new MySqlConnection(_cs);
        return await db.QuerySingleAsync<int>("sp_oferta_dia_guardar", new
        {
            p_id = id,
            p_dia = d.DiaSemana,
            p_id_producto = d.IdProducto,
            p_porcentaje = d.Porcentaje,
            p_orden = d.Orden,
            p_activo = d.Activo ? 1 : 0
        }, commandType: CommandType.StoredProcedure);
    }

    // Devuelve el public_id de la imagen anterior (si había) para borrarla de Cloudinary
    public async Task<string?> GuardarImagen(int id, string url, string publicId)
    {
        using var db = new MySqlConnection(_cs);
        return await db.QuerySingleAsync<string?>("sp_oferta_dia_imagen_guardar",
            new { p_id = id, p_url = url, p_public_id = publicId },
            commandType: CommandType.StoredProcedure);
    }

    public async Task<string?> QuitarImagen(int id)
    {
        using var db = new MySqlConnection(_cs);
        return await db.QuerySingleAsync<string?>("sp_oferta_dia_imagen_quitar",
            new { p_id = id }, commandType: CommandType.StoredProcedure);
    }

    public async Task<string?> Eliminar(int id)
    {
        using var db = new MySqlConnection(_cs);
        return await db.QuerySingleAsync<string?>("sp_oferta_dia_eliminar",
            new { p_id = id }, commandType: CommandType.StoredProcedure);
    }
}