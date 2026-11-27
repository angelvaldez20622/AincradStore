using System.Data;
using Dapper;
using MySqlConnector;
using Api_Aincrad.Models;

namespace Api_Aincrad.Repositories;

public class ResenaRepository
{
    private readonly string _cs;
    public ResenaRepository(IConfiguration config) { _cs = config.GetConnectionString("Default")!; }

    public async Task<ResenasRespuesta> Listar(int idProducto, int? idUsuario)
    {
        using var db = new MySqlConnection(_cs);
        using var multi = await db.QueryMultipleAsync("sp_resenas_listar",
            new { p_id_producto = idProducto, p_id_usuario = idUsuario },
            commandType: CommandType.StoredProcedure);

        var respuesta = new ResenasRespuesta();
        respuesta.Resenas = (await multi.ReadAsync<Resena>()).ToList();

        foreach (var fila in await multi.ReadAsync<DistribucionFila>())
        {
            if (fila.Estrellas >= 1 && fila.Estrellas <= 5)
                respuesta.Distribucion[fila.Estrellas - 1] = fila.Total;
        }
        return respuesta;
    }

    public async Task<MiResena> Mia(int idProducto, int idUsuario)
    {
        using var db = new MySqlConnection(_cs);
        return await db.QuerySingleAsync<MiResena>("sp_resena_mia",
            new { p_id_producto = idProducto, p_id_usuario = idUsuario },
            commandType: CommandType.StoredProcedure);
    }

    public async Task<ResenaResumen> Guardar(int idProducto, int idUsuario, int calificacion, string? comentario)
    {
        using var db = new MySqlConnection(_cs);
        return await db.QuerySingleAsync<ResenaResumen>("sp_resena_guardar", new
        {
            p_id_producto = idProducto,
            p_id_usuario = idUsuario,
            p_calificacion = calificacion,
            p_comentario = comentario
        }, commandType: CommandType.StoredProcedure);
    }

    public async Task<ResenaResumen> Eliminar(int id, int idUsuario, bool esAdmin)
    {
        using var db = new MySqlConnection(_cs);
        return await db.QuerySingleAsync<ResenaResumen>("sp_resena_eliminar", new
        {
            p_id = id,
            p_id_usuario = idUsuario,
            p_es_admin = esAdmin ? 1 : 0
        }, commandType: CommandType.StoredProcedure);
    }
}