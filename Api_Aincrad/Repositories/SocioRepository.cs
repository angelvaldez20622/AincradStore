using System.Data;
using Api_Aincrad.Models;
using Dapper;
using MySqlConnector;

namespace Api_Aincrad.Repositories;

public class SocioRepository
{
    private readonly string _cs;

    public SocioRepository(IConfiguration config)
    {
        _cs = config.GetConnectionString("Default")!;
    }

    public async Task<int> Crear(int idUsuario, string motivo)
    {
        using var conn = new MySqlConnection(_cs);
        return await conn.QuerySingleAsync<int>("sp_solicitud_socio_crear",
            new { p_id_usuario = idUsuario, p_motivo = motivo },
            commandType: CommandType.StoredProcedure);
    }

    public async Task<SolicitudSocio?> Mia(int idUsuario)
    {
        using var conn = new MySqlConnection(_cs);
        return await conn.QueryFirstOrDefaultAsync<SolicitudSocio>("sp_solicitud_socio_mia",
            new { p_id_usuario = idUsuario }, commandType: CommandType.StoredProcedure);
    }

    public async Task<IEnumerable<SolicitudSocio>> Listar(string? estado)
    {
        using var conn = new MySqlConnection(_cs);
        return await conn.QueryAsync<SolicitudSocio>("sp_solicitudes_socio_listar",
            new { p_estado = estado }, commandType: CommandType.StoredProcedure);
    }

    public async Task Resolver(int id, bool aprobar, int idAdmin)
    {
        using var conn = new MySqlConnection(_cs);
        await conn.ExecuteAsync("sp_solicitud_socio_resolver",
            new { p_id = id, p_aprobar = aprobar ? 1 : 0, p_id_admin = idAdmin },
            commandType: CommandType.StoredProcedure);
    }
}