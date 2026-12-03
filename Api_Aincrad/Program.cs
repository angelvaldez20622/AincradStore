using System.Text;
using Api_Aincrad.Repositories;
using Api_Aincrad.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;

Dapper.DefaultTypeMap.MatchNamesWithUnderscores = true;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();

builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(opciones =>
    {
        opciones.MapInboundClaims = false; // los claims conservan sus nombres: sub, name, email, role
        opciones.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = builder.Configuration["Jwt:Issuer"],
            ValidateAudience = true,
            ValidAudience = builder.Configuration["Jwt:Audience"],
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(builder.Configuration["Jwt:Key"]!)),
            ValidateLifetime = true,
            NameClaimType = "name",
            RoleClaimType = "role",
        };
    });
builder.Services.AddAuthorization();

// Repositories
builder.Services.AddScoped<SaludRepository>();
builder.Services.AddScoped<ProductoRepository>();
builder.Services.AddScoped<CatalogoRepository>();
builder.Services.AddScoped<UsuarioRepository>();
builder.Services.AddScoped<SocioRepository>();
builder.Services.AddScoped<PedidoRepository>();
builder.Services.AddScoped<OfertaRepository>();
builder.Services.AddScoped<ResenaRepository>();

// Services
builder.Services.AddScoped<ProductoService>();
builder.Services.AddScoped<CatalogoService>();
builder.Services.AddScoped<AuthService>();
builder.Services.AddScoped<SocioService>(); 
builder.Services.AddScoped<ImagenService>();
builder.Services.AddScoped<PedidoService>();
builder.Services.AddScoped<OfertaService>();
builder.Services.AddScoped<ResenaService>();
builder.Services.AddSingleton<CorreoService>();

var app = builder.Build();

app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

app.Run();