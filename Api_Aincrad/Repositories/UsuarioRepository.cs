using System.Data;
using Api_Aincrad.Models;
using Dapper;
using MySqlConnector;

namespace Api_Aincrad.Repositories;

public class UsuarioRepository
{
    private readonly string _cs;

    public UsuarioRepository(IConfiguration config)
    {
        _cs = config.GetConnectionString("Default")!;
    }

    public async Task<int> Registrar(string nombre, string correo, string passwordHash)
    {
        using var conn = new MySqlConnection(_cs);
        return await conn.QuerySingleAsync<int>("sp_usuario_registrar",
            new { p_nombre = nombre, p_correo = correo, p_password_hash = passwordHash },
            commandType: CommandType.StoredProcedure);
    }

    public async Task<Usuario?> ObtenerPorCorreo(string correo)
    {
        using var conn = new MySqlConnection(_cs);
        return await conn.QueryFirstOrDefaultAsync<Usuario>("sp_usuario_obtener_por_correo",
            new { p_correo = correo }, commandType: CommandType.StoredProcedure);
    }

    public async Task<UsuarioSesion?> Obtener(int id)
    {
        using var conn = new MySqlConnection(_cs);
        return await conn.QueryFirstOrDefaultAsync<UsuarioSesion>("sp_usuario_obtener",
            new { p_id = id }, commandType: CommandType.StoredProcedure);
    }
}