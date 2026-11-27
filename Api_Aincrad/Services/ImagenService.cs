using CloudinaryDotNet;
using CloudinaryDotNet.Actions;

namespace Api_Aincrad.Services;

public class ImagenInvalidaException : Exception
{
    public ImagenInvalidaException(string mensaje) : base(mensaje) { }
}

public class ImagenNoSubidaException : Exception
{
    public ImagenNoSubidaException(string mensaje) : base(mensaje) { }
}

public class ImagenService
{
    private static readonly string[] TiposPermitidos = { "image/jpeg", "image/png", "image/webp" };
    private const long TamanoMaximo = 5 * 1024 * 1024; // 5 MB

    private readonly Cloudinary _cloudinary;
    private readonly string _carpeta;

    public ImagenService(IConfiguration config)
    {
        var cuenta = new Account(
            config["Cloudinary:CloudName"]!,
            config["Cloudinary:ApiKey"]!,
            config["Cloudinary:ApiSecret"]!);

        _cloudinary = new Cloudinary(cuenta);
        _cloudinary.Api.Secure = true;
        _carpeta = config["Cloudinary:Carpeta"] ?? "aincrad/productos";
    }

    public async Task<(string Url, string PublicId)> Subir(IFormFile archivo)
    {
        if (!TiposPermitidos.Contains(archivo.ContentType))
            throw new ImagenInvalidaException($"{archivo.FileName}: solo se permiten imágenes JPG, PNG o WebP");

        if (archivo.Length == 0 || archivo.Length > TamanoMaximo)
            throw new ImagenInvalidaException($"{archivo.FileName}: cada imagen debe pesar 5 MB o menos");

        await using var stream = archivo.OpenReadStream();

        var parametros = new ImageUploadParams
        {
            File = new FileDescription(archivo.FileName, stream),
            Folder = _carpeta,
            // Se guarda ya reducida (máximo 1200 px) para no gastar espacio de más
            Transformation = new Transformation().Width(1200).Height(1200).Crop("limit").Quality("auto"),
        };

        var resultado = await _cloudinary.UploadAsync(parametros);
        if (resultado.Error is not null)
            throw new ImagenNoSubidaException($"No se pudo subir la imagen: {resultado.Error.Message}");

        return (resultado.SecureUrl.ToString(), resultado.PublicId);
    }

    public async Task Eliminar(string publicId)
    {
        await _cloudinary.DestroyAsync(new DeletionParams(publicId));
    }
}