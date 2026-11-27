using System.Data;
using Dapper;
using MySqlConnector;

namespace Api_Aincrad.Repositories;

public class SaludRepository
{
    private readonly string _cs;

    public SaludRepository(IConfiguration config)
    {
        _cs = config.GetConnectionString("Default")!;
    }

    public async Task<int> ObtenerSalud()
    {
        using var conn = new MySqlConnection(_cs);
        return await conn.QueryFirstAsync<int>("sp_salud", commandType: CommandType.StoredProcedure);
    }
}
