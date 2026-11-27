using System.ComponentModel.DataAnnotations;

namespace Api_Aincrad.Models;

public class SolicitudSocio
{
    public int Id { get; set; }
    public int IdUsuario { get; set; }
    public string Nombre { get; set; } = "";
    public string Correo { get; set; } = "";
    public string Motivo { get; set; } = "";
    public string Estado { get; set; } = "pendiente";
    public DateTime FechaSolicitud { get; set; }
    public DateTime? FechaResolucion { get; set; }
}

public class SolicitudSocioDto
{
    [Required, StringLength(500, MinimumLength = 10)]
    public string Motivo { get; set; } = "";
}

public class ResolverSolicitudDto
{
    public bool Aprobar { get; set; }
}