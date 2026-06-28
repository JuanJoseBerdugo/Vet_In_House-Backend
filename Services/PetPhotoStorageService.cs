using System.Net.Http.Headers;
using Microsoft.AspNetCore.Http;

namespace VetInHouse.Services;

public class PetPhotoStorageService(SupabaseService supabase, HttpClient httpClient)
{
    private const string BucketName = "pet-photos";
    private const long MaxFileSize = 5 * 1024 * 1024;

    private static readonly Dictionary<string, string> AllowedContentTypes = new(StringComparer.OrdinalIgnoreCase)
    {
        ["image/jpeg"] = ".jpg",
        ["image/png"] = ".png",
        ["image/webp"] = ".webp"
    };

    public async Task<string> UploadAsync(Guid ownerId, IFormFile file, CancellationToken cancellationToken = default)
    {
        if (file.Length <= 0)
            throw new ArgumentException("Selecciona una imagen válida");

        if (file.Length > MaxFileSize)
            throw new ArgumentException("La imagen no puede pesar más de 5 MB");

        if (!AllowedContentTypes.TryGetValue(file.ContentType, out var extension))
            throw new ArgumentException("Solo puedes subir imágenes JPG, PNG o WEBP");

        var objectPath = $"mascotas/{ownerId:N}/{Guid.NewGuid():N}{extension}";
        var uploadUrl = $"{supabase.Url.TrimEnd('/')}/storage/v1/object/{BucketName}/{objectPath}";

        await using var stream = file.OpenReadStream();
        using var request = new HttpRequestMessage(HttpMethod.Post, uploadUrl);
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", supabase.ServiceRoleKey);
        request.Headers.TryAddWithoutValidation("apikey", supabase.ServiceRoleKey);
        request.Headers.TryAddWithoutValidation("x-upsert", "false");
        request.Content = new StreamContent(stream);
        request.Content.Headers.ContentType = new MediaTypeHeaderValue(file.ContentType);
        request.Content.Headers.ContentLength = file.Length;

        using var response = await httpClient.SendAsync(request, cancellationToken);
        if (!response.IsSuccessStatusCode)
        {
            var detail = await response.Content.ReadAsStringAsync(cancellationToken);
            throw new InvalidOperationException($"No pude subir la foto a Supabase Storage. {detail}");
        }

        var publicPath = string.Join("/", objectPath.Split('/').Select(Uri.EscapeDataString));
        return $"{supabase.Url.TrimEnd('/')}/storage/v1/object/public/{BucketName}/{publicPath}";
    }
}
