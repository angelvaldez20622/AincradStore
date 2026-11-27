using System.ComponentModel.DataAnnotations;

namespace Api_Aincrad.Models;

public class Usuario
{
    public int Id { get; set; }
    public string Nombre { get; set; } = "";
    public string Correo { get; set; } = "";
    public string PasswordHash { get; set; } = "";
    public string Rol { get; set; } = "cliente";
}

public class UsuarioSesion
{
    public int Id { get; set; }
    public string Nombre { get; set; } = "";
    public string Correo { get; set; } = "";
    public string Rol { get; set; } = "cliente";
}

public class RegistroDto
{
    [Required, StringLength(100, MinimumLength = 2)]
    public string Nombre { get; set; } = "";

    [Required, EmailAddress, StringLength(150)]
    public string Correo { get; set; } = "";

    [Required, StringLength(72, MinimumLength = 8)]
    public string Password { get; set; } = "";
}

public class LoginDto
{
    [Required]
    public string Correo { get; set; } = "";

    [Required]
    public string Password { get; set; } = "";
}

public class AuthRespuesta
{
    public string Token { get; set; } = "";
    public UsuarioSesion Usuario { get; set; } = new();
}