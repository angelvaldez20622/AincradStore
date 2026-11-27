using System.Data;
using Api_Aincrad.Models;
using Dapper;
using MySqlConnector;

namespace Api_Aincrad.Repositories;

public class CatalogoRepository
{
    private readonly string _cs;

    public CatalogoRepository(IConfiguration config)
    {
        _cs = config.GetConnectionString("Default")!;
    }

    public async Task<IEnumerable<CatalogoItem>> Categorias()
    {
        using var conn = new MySqlConnection(_cs);
        return await conn.QueryAsync<CatalogoItem>("sp_categorias_listar",
            commandType: CommandType.StoredProcedure);
    }

    public async Task<IEnumerable<CatalogoItem>> Plataformas()
    {
        using var conn = new MySqlConnection(_cs);
        return await conn.QueryAsync<CatalogoItem>("sp_plataformas_listar",
            commandType: CommandType.StoredProcedure);
    }
}
