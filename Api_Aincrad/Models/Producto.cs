using System.ComponentModel.DataAnnotations;

namespace Api_Aincrad.Models;

public class Producto
{
    public int Id { get; set; }
    public string Nombre { get; set; } = "";
    public string Descripcion { get; set; } = "";
    public string? Caracteristicas { get; set; }
    public int IdCategoria { get; set; }
    public string Categoria { get; set; } = "";
    public int? IdVendedor { get; set; }
    public string Condicion { get; set; } = "";
    public string? Conectividad { get; set; }
    public decimal Precio { get; set; }
    public decimal? PrecioOferta { get; set; }
    public DateTime? OfertaHasta { get; set; }
    public int Stock { get; set; }
    public int Ventas { get; set; }
    public decimal CalificacionPromedio { get; set; }
    public int TotalResenas { get; set; }
    public string? ImagenUrl { get; set; }   // la primera imagen (para el resumen)
    public string? Plataformas { get; set; }
    public List<ProductoImagen> Imagenes { get; set; } = new(); // solo en el detalle
}

public class ProductoImagen
{
    public int Id { get; set; }
    public string Url { get; set; } = "";
    public int Orden { get; set; }
}

public class ProductoFiltro
{
    public string? Buscar { get; set; }
    public int? IdCategoria { get; set; }
    public int? IdPlataforma { get; set; }
    public string? Condicion { get; set; }
    public decimal? PrecioMin { get; set; }
    public decimal? PrecioMax { get; set; }
    public bool SoloOferta { get; set; }
    public string? Orden { get; set; }
}

public class ProductoGuardarDto
{
    [Required, StringLength(150, MinimumLength = 3)]
    public string Nombre { get; set; } = "";

    [Required, StringLength(500, MinimumLength = 10)]
    public string Descripcion { get; set; } = "";

    [StringLength(500)]
    public string? Caracteristicas { get; set; }

    [Range(1, int.MaxValue)]
    public int IdCategoria { get; set; }

    [Required, RegularExpression("^(Nuevo|Original|Reconstruido)$")]
    public string Condicion { get; set; } = "Nuevo";

    [StringLength(60)]
    public string? Conectividad { get; set; }

    [Range(0.01, 1000000)]
    public decimal Precio { get; set; }

    [Range(0.01, 1000000)]
    public decimal? PrecioOferta { get; set; }

    public DateTime? OfertaHasta { get; set; }

    [Range(0, int.MaxValue)]
    public int Stock { get; set; }

    public List<int> Plataformas { get; set; } = new();
}

public class CatalogoItem
{
    public int Id { get; set; }
    public string Nombre { get; set; } = "";
}