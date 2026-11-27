using Api_Aincrad.Models;
using Api_Aincrad.Repositories;

namespace Api_Aincrad.Services;

public class ResenaService
{
    private readonly ResenaRepository _repo;
    public ResenaService(ResenaRepository repo) { _repo = repo; }

    public Task<ResenasRespuesta> Listar(int idProducto, int? idUsuario) => _repo.Listar(idProducto, idUsuario);

    public Task<MiResena> Mia(int idProducto, int idUsuario) => _repo.Mia(idProducto, idUsuario);

    public Task<ResenaResumen> Guardar(int idProducto, int idUsuario, ResenaGuardarDto dto)
    {
        // Un comentario vacío se guarda como "sin comentario"
        var comentario = string.IsNullOrWhiteSpace(dto.Comentario) ? null : dto.Comentario.Trim();
        return _repo.Guardar(idProducto, idUsuario, dto.Calificacion, comentario);
    }

    public Task<ResenaResumen> Eliminar(int id, int idUsuario, bool esAdmin) => _repo.Eliminar(id, idUsuario, esAdmin);
}