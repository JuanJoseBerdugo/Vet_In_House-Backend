using Postgrest;
using VetInHouse.Entities;
using VetInHouse.Models;

namespace VetInHouse.Services;

public class MarketingService(SupabaseService supabase)
{
    public async Task<List<PromocionPetshopResponse>> GetPromocionesAsync()
    {
        var result = await supabase.AdminClient
            .From<PromocionPetshopEntity>()
            .Filter("activo", Constants.Operator.Equals, "true")
            .Get();

        var now = DateTime.UtcNow.Date;

        return result.Models
            .Where(p => (p.FechaInicio is null || p.FechaInicio.Value.Date <= now)
                && (p.FechaFin is null || p.FechaFin.Value.Date >= now))
            .OrderBy(p => p.Orden)
            .ThenBy(p => p.Titulo)
            .Select(ToPromocionResponse)
            .ToList();
    }

    public async Task<List<AliadoServicioResponse>> GetAliadosAsync(string? tipoServicio)
    {
        var query = supabase.AdminClient
            .From<AliadoServicioEntity>()
            .Filter("activo", Constants.Operator.Equals, "true");

        if (!string.IsNullOrWhiteSpace(tipoServicio))
        {
            query = query.Filter("tipo_servicio", Constants.Operator.Equals, NormalizarTipo(tipoServicio));
        }

        var result = await query.Get();

        return result.Models
            .OrderBy(a => a.TipoServicio)
            .ThenByDescending(a => a.Rating)
            .ThenBy(a => a.EtaMin)
            .Select(ToAliadoResponse)
            .ToList();
    }

    public async Task<List<ServicioExtraResponse>> GetExtrasAsync(string? tipoServicio)
    {
        var query = supabase.AdminClient
            .From<ServicioExtraEntity>()
            .Filter("activo", Constants.Operator.Equals, "true");

        if (!string.IsNullOrWhiteSpace(tipoServicio))
        {
            query = query.Filter("tipo_servicio", Constants.Operator.Equals, NormalizarTipo(tipoServicio));
        }

        var result = await query.Get();

        return result.Models
            .OrderBy(e => e.TipoServicio)
            .ThenBy(e => e.Orden)
            .Select(ToExtraResponse)
            .ToList();
    }

    public async Task<List<PlanPremiumResponse>> GetPlanesPremiumAsync()
    {
        var result = await supabase.AdminClient
            .From<PlanPremiumEntity>()
            .Filter("activo", Constants.Operator.Equals, "true")
            .Get();

        return result.Models
            .OrderBy(p => p.Orden)
            .Select(ToPlanResponse)
            .ToList();
    }

    public async Task<List<ResenaServicioResponse>> GetResenasAsync(Guid aliadoId)
    {
        var result = await supabase.AdminClient
            .From<ResenaServicioEntity>()
            .Filter("activo", Constants.Operator.Equals, "true")
            .Filter("aliado_id", Constants.Operator.Equals, aliadoId.ToString())
            .Get();

        return result.Models
            .OrderByDescending(r => r.CreatedAt)
            .Select(ToResenaResponse)
            .ToList();
    }

    public async Task<List<DisponibilidadAliadoResponse>> GetDisponibilidadAsync(Guid aliadoId)
    {
        var result = await supabase.AdminClient
            .From<DisponibilidadAliadoEntity>()
            .Filter("activo", Constants.Operator.Equals, "true")
            .Filter("aliado_id", Constants.Operator.Equals, aliadoId.ToString())
            .Get();

        return result.Models
            .OrderBy(d => d.DiaSemana)
            .ThenBy(d => d.HoraInicio)
            .Select(ToDisponibilidadResponse)
            .ToList();
    }

    private static string NormalizarTipo(string tipoServicio)
    {
        var tipo = tipoServicio.Trim().ToLowerInvariant();
        return tipo switch
        {
            "vet" => "veterinaria",
            "pelu" => "peluqueria",
            "walker" => "paseo",
            "groomer" => "peluqueria",
            _ => tipo
        };
    }

    private static AliadoServicioResponse ToAliadoResponse(AliadoServicioEntity a) =>
        new(
            a.Id,
            a.TipoServicio,
            a.Nombre,
            a.FotoUrl,
            a.Bio,
            a.Rating,
            a.Reviews,
            a.DistanciaKm,
            a.EtaMin,
            a.Hue,
            a.Badge,
            SplitList(a.Especialidades),
            a.PrecioBase,
            a.ExperienciaAnios
        );

    private static ServicioExtraResponse ToExtraResponse(ServicioExtraEntity e) =>
        new(e.Id, e.TipoServicio, e.Nombre, e.Descripcion, e.Precio, e.Orden);

    private static PlanPremiumResponse ToPlanResponse(PlanPremiumEntity p) =>
        new(p.Id, p.Nombre, p.Descripcion, p.PrecioMensual, p.Etiqueta, SplitList(p.Beneficios), p.Orden);

    private static PromocionPetshopResponse ToPromocionResponse(PromocionPetshopEntity p) =>
        new(
            p.Id,
            p.Titulo,
            p.Descripcion,
            p.ImagenUrl,
            p.CtaLabel,
            p.Tipo,
            p.DescuentoPorcentaje,
            p.ProductoId,
            p.FechaInicio,
            p.FechaFin,
            p.Orden
        );

    private static ResenaServicioResponse ToResenaResponse(ResenaServicioEntity r) =>
        new(r.Id, r.AliadoId, r.ClienteNombre, r.Rating, r.Comentario, r.CreatedAt);

    private static DisponibilidadAliadoResponse ToDisponibilidadResponse(DisponibilidadAliadoEntity d) =>
        new(d.Id, d.AliadoId, d.DiaSemana, d.HoraInicio, d.HoraFin);

    private static List<string> SplitList(string value) =>
        value.Split('|', StringSplitOptions.TrimEntries | StringSplitOptions.RemoveEmptyEntries).ToList();
}
