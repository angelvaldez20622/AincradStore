namespace Api_Aincrad.Models;

public class Pedido
{
    public int Id { get; set; }
    public string Numero { get; set; } = "";
    public int? IdUsuario { get; set; }
    public string Correo { get; set; } = "";
    public string Nombre { get; set; } = "";
    public string Telefono { get; set; } = "";
    public string Direccion { get; set; } = "";
    public string Ciudad { get; set; } = "";
    public string EstadoEnvio { get; set; } = "";
    public string Cp { get; set; } = "";
    public string MetodoEnvio { get; set; } = "";
    public decimal CostoEnvio { get; set; }
    public decimal Subtotal { get; set; }
    public decimal Descuento { get; set; }
    public string? CuponCodigo { get; set; }
    public decimal Total { get; set; }
    public string MetodoPago { get; set; } = "";
    public string Estado { get; set; } = "";
    public string? ReferenciaPago { get; set; }
    public DateTime Creado { get; set; }
    public int Articulos { get; set; }
    public List<PedidoItem> Items { get; set; } = new();
}

public class PedidoItem
{
    public int IdProducto { get; set; }
    public string Nombre { get; set; } = "";
    public decimal Precio { get; set; }
    public int Cantidad { get; set; }
}

public class PedidoLinea
{
    public int Id { get; set; }
    public int Cantidad { get; set; }
}

public class PedidoCotizar
{
    public List<PedidoLinea> Items { get; set; } = new();
    public string MetodoEnvio { get; set; } = "estandar";
    public string? Cupon { get; set; }
    public string? Correo { get; set; }
}

public class PedidoCrear
{
    public string Correo { get; set; } = "";
    public string Nombre { get; set; } = "";
    public string Telefono { get; set; } = "";
    public string Direccion { get; set; } = "";
    public string Ciudad { get; set; } = "";
    public string EstadoEnvio { get; set; } = "";
    public string Cp { get; set; } = "";
    public string MetodoEnvio { get; set; } = "estandar";
    public string MetodoPago { get; set; } = "tarjeta";
    public string? Cupon { get; set; }
    public List<PedidoLinea> Items { get; set; } = new();
}

public class Cotizacion
{
    public decimal Subtotal { get; set; }
    public decimal Descuento { get; set; }
    public decimal CostoEnvio { get; set; }
    public decimal Total { get; set; }
    public string? Cupon { get; set; }
    public string? Mensaje { get; set; }
    public decimal EnvioGratisDesde { get; set; }
}

public class DatosEnvio
{
    public string Telefono { get; set; } = "";
    public string Direccion { get; set; } = "";
    public string Ciudad { get; set; } = "";
    public string EstadoEnvio { get; set; } = "";
    public string Cp { get; set; } = "";
}