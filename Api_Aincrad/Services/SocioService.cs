using Api_Aincrad.Models;
using Api_Aincrad.Repositories;

namespace Api_Aincrad.Services;

public class SocioService
{
    private readonly SocioRepository _repo;

    public SocioService(SocioRepository repo)
    {
        _repo = repo;
    }

    public Task<int> Solicitar(int idUsuario, string motivo) => _repo.Crear(idUsuario, motivo);

    public Task<SolicitudSocio?> MiSolicitud(int idUsuario) => _repo.Mia(idUsuario);

    public Task<IEnumerable<SolicitudSocio>> Listar(string? estado) => _repo.Listar(estado);

    public Task Resolver(int id, bool aprobar, int idAdmin) => _repo.Resolver(id, aprobar, idAdmin);
}