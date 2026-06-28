using Postgrest;
using VetInHouse.Entities;
using VetInHouse.Models;

namespace VetInHouse.Services;

public class SaludMascotasService(SupabaseService supabase, MascotasService mascotasService)
{
    public async Task<List<VacunaMascotaResponse>?> GetVacunasAsync(Guid mascotaId, Guid ownerId)
    {
        if (await mascotasService.GetByIdAsync(mascotaId, ownerId) is null) return null;

        var result = await supabase.AdminClient
            .From<VacunaMascotaEntity>()
            .Filter("mascota_id", Constants.Operator.Equals, mascotaId.ToString())
            .Order("fecha_aplicacion", Constants.Ordering.Descending)
            .Get();

        return result.Models.Select(ToVacunaResponse).ToList();
    }

    public async Task<VacunaMascotaResponse?> CrearVacunaAsync(
        Guid mascotaId,
        Guid ownerId,
        CrearVacunaMascotaRequest request)
    {
        if (await mascotasService.GetByIdAsync(mascotaId, ownerId) is null) return null;

        var entity = new VacunaMascotaEntity
        {
            MascotaId = mascotaId,
            Nombre = request.Nombre,
            FechaAplicacion = request.FechaAplicacion,
            FechaProxima = request.FechaProxima,
            Veterinario = request.Veterinario,
            Lote = request.Lote,
            Notas = request.Notas,
            DocumentoUrl = request.DocumentoUrl
        };

        var inserted = await supabase.AdminClient.From<VacunaMascotaEntity>().Insert(entity);
        return ToVacunaResponse(inserted.Models.First());
    }

    public async Task<List<HistorialMedicoMascotaResponse>?> GetHistorialAsync(Guid mascotaId, Guid ownerId)
    {
        if (await mascotasService.GetByIdAsync(mascotaId, ownerId) is null) return null;

        var result = await supabase.AdminClient
            .From<HistorialMedicoMascotaEntity>()
            .Filter("mascota_id", Constants.Operator.Equals, mascotaId.ToString())
            .Order("fecha", Constants.Ordering.Descending)
            .Get();

        return result.Models.Select(ToHistorialResponse).ToList();
    }

    public async Task<HistorialMedicoMascotaResponse?> CrearHistorialAsync(
        Guid mascotaId,
        Guid ownerId,
        CrearHistorialMedicoMascotaRequest request)
    {
        if (await mascotasService.GetByIdAsync(mascotaId, ownerId) is null) return null;

        var entity = new HistorialMedicoMascotaEntity
        {
            MascotaId = mascotaId,
            Tipo = string.IsNullOrWhiteSpace(request.Tipo) ? "consulta" : request.Tipo,
            Titulo = request.Titulo,
            Descripcion = request.Descripcion,
            Fecha = request.Fecha ?? DateTime.UtcNow,
            Profesional = request.Profesional,
            DocumentoUrl = request.DocumentoUrl
        };

        var inserted = await supabase.AdminClient.From<HistorialMedicoMascotaEntity>().Insert(entity);
        return ToHistorialResponse(inserted.Models.First());
    }

    private static VacunaMascotaResponse ToVacunaResponse(VacunaMascotaEntity v) =>
        new(v.Id, v.MascotaId, v.Nombre, v.FechaAplicacion, v.FechaProxima,
            v.Veterinario, v.Lote, v.Notas, v.DocumentoUrl);

    private static HistorialMedicoMascotaResponse ToHistorialResponse(HistorialMedicoMascotaEntity h) =>
        new(h.Id, h.MascotaId, h.Tipo, h.Titulo, h.Descripcion, h.Fecha,
            h.Profesional, h.DocumentoUrl);
}
