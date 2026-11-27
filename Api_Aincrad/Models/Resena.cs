using System.ComponentModel.DataAnnotations;

namespace Api_Aincrad.Models;

public class Resena
{
    public int Id { get; set; }
    public int IdUsuario { get; set; }
    public string Autor { get; set; } = "";
    public int Calificacion { get; set; }
    public string? Comentario { get; set; }
    public DateTime Creado { get; set; }
    public DateTime Actualizado { get; set; }
    public int EsMia { get; set; }
}

public class DistribucionFila
{
    public int Estrellas { get; set; }
    public int Total { get; set; }
}

public class ResenasRespuesta
{
    public List<Resena> Resenas { get; set; } = new();
    public int[] Distribucion { get; set; } = new int[5]; // posición 0 = 1 estrella ... posición 4 = 5 estrellas
}

public class MiResena
{
    public int Compro { get; set; }
    public int? Id { get; set; }
    public int? Calificacion { get; set; }
    public string? Comentario { get; set; }
}

public class ResenaResumen
{
    public decimal Promedio { get; set; }
    public int Total { get; set; }
}

public class ResenaGuardarDto
{
    [Range(1, 5)]
    public int Calificacion { get; set; }

    [StringLength(1000)]
    public string? Comentario { get; set; }
}