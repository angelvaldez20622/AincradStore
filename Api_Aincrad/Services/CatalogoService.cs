using Api_Aincrad.Models;
using Api_Aincrad.Repositories;

namespace Api_Aincrad.Services;

public class CatalogoService
{
    private readonly CatalogoRepository _repo;

    public CatalogoService(CatalogoRepository repo)
    {
        _repo = repo;
    }

    public Task<IEnumerable<CatalogoItem>> Categorias() => _repo.Categorias();

    public Task<IEnumerable<CatalogoItem>> Plataformas() => _repo.Plataformas();
}
