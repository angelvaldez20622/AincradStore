using System.Security.Claims;
using System.Text;
using Api_Aincrad.Models;
using Api_Aincrad.Repositories;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;

namespace Api_Aincrad.Services;

public class AuthService
{
    private readonly UsuarioRepository _repo;
    private readonly IConfiguration _config;

    public AuthService(UsuarioRepository repo, IConfiguration config)
    {
        _repo = repo;
        _config = config;
    }

    public async Task<AuthRespuesta> Registrar(RegistroDto dto)
    {
        var nombre = dto.Nombre.Trim();
        var correo = dto.Correo.Trim().ToLowerInvariant();
        var hash = BCrypt.Net.BCrypt.HashPassword(dto.Password);

        var id = await _repo.Registrar(nombre, correo, hash);
        var usuario = new UsuarioSesion { Id = id, Nombre = nombre, Correo = correo, Rol = "cliente" };
        return new AuthRespuesta { Token = GenerarToken(usuario), Usuario = usuario };
    }

    public async Task<AuthRespuesta?> Login(LoginDto dto)
    {
        var u = await _repo.ObtenerPorCorreo(dto.Correo.Trim().ToLowerInvariant());
        if (u is null || !BCrypt.Net.BCrypt.Verify(dto.Password, u.PasswordHash)) return null;

        var usuario = new UsuarioSesion { Id = u.Id, Nombre = u.Nombre, Correo = u.Correo, Rol = u.Rol };
        return new AuthRespuesta { Token = GenerarToken(usuario), Usuario = usuario };
    }

    public Task<UsuarioSesion?> Perfil(int id) => _repo.Obtener(id);

    private string GenerarToken(UsuarioSesion u)
    {
        var llave = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_config["Jwt:Key"]!));
        var minutos = int.Parse(_config["Jwt:ExpiraMinutos"] ?? "480");

        var descriptor = new SecurityTokenDescriptor
        {
            Subject = new ClaimsIdentity(new[]
            {
                new Claim("sub", u.Id.ToString()),
                new Claim("name", u.Nombre),
                new Claim("email", u.Correo),
                new Claim("role", u.Rol),
            }),
            Issuer = _config["Jwt:Issuer"],
            Audience = _config["Jwt:Audience"],
            Expires = DateTime.UtcNow.AddMinutes(minutos),
            SigningCredentials = new SigningCredentials(llave, SecurityAlgorithms.HmacSha256),
        };

        return new JsonWebTokenHandler().CreateToken(descriptor);
    }
    public async Task<AuthRespuesta?> Renovar(int id)
    {
        var usuario = await _repo.Obtener(id);
        return usuario is null
            ? null
            : new AuthRespuesta { Token = GenerarToken(usuario), Usuario = usuario };
    }
}