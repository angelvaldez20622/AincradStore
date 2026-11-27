using System.ComponentModel.DataAnnotations;

namespace Api_Aincrad.Models;

// Lo que ve el cliente en el carrusel: un producto con la imagen de la oferta
public class OfertaDia : Producto
{
    public string? ImagenOferta { get; set; }
}

// Lo que ve el administrador al gestionarlas
public class OfertaDiaAdmin
{
    public int Id { get; set; }
    public int DiaSemana { get; set; }   // 0 = lunes ... 6 = domingo
    public int IdProducto { get; set; }
    public string Producto { get; set; } = "";
    public decimal Precio { get; set; }
    public int Stock { get; set; }
    public decimal Porcentaje { get; set; }
    public int Orden { get; set; }
    public int Activo { get; set; }
    public string? ImagenUrl { get; set; }
    public decimal PrecioConOferta { get; set; }
    public string? ProductoImagen { get; set; }
}

public class OfertaDiaGuardarDto
{
    [Range(0, 6)]
    public int DiaSemana { get; set; }

    [Range(1, int.MaxValue)]
    public int IdProducto { get; set; }

    [Range(1, 70)]
    public decimal Porcentaje { get; set; }

    [Range(0, 50)]
    public int Orden { get; set; }

    public bool Activo { get; set; } = true;
}